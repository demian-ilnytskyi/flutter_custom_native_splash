package com.example.example

import android.content.ContentProvider
import android.content.ContentValues
import android.content.Context
import android.content.MutableContextWrapper
import android.database.Cursor
import android.hardware.display.DisplayManager
import android.net.Uri
import android.opengl.EGL14
import android.os.Process
import android.util.DisplayMetrics
import android.view.ContextThemeWrapper
import android.view.Display
import android.view.LayoutInflater
import android.view.View
import android.view.ViewGroup
import android.widget.FrameLayout
import android.widget.TextView
import java.util.concurrent.CountDownLatch
import java.util.concurrent.TimeUnit
import java.util.concurrent.atomic.AtomicBoolean
import java.util.concurrent.atomic.AtomicInteger

/**
 * Cold-start pre-warm. Content providers are created inside bindApplication,
 * ~20-40 ms before SplashActivity.onCreate, while the main thread mostly sits
 * in binder calls to system_server (finishAttachApplication, addToDisplay).
 * A background thread uses that window to inflate the splash tree, apply the
 * scale tags and measure it (class init, drawable parsing, font load, text
 * shaping), so onCreate only has to attach the finished tree.
 *
 * The hand-off never blocks on a worker that has not finished inflating:
 * onCreate then cancels it and inflates itself, exactly like without pre-warm.
 * Note: a ProgressBar built off the main thread routes setProgress() through
 * View.post(), so its drawable updates one looper message later.
 */
class SplashPrewarm : ContentProvider() {
    override fun onCreate(): Boolean {
        try {
            Process.setThreadPriority(Process.THREAD_PRIORITY_URGENT_DISPLAY)
        } catch (_: Throwable) {
        }
        val app = context?.applicationContext ?: return false
        start(app)
        return true
    }

    override fun query(u: Uri, p: Array<String>?, s: String?, a: Array<String>?, o: String?): Cursor? = null
    override fun getType(uri: Uri): String? = null
    override fun insert(uri: Uri, values: ContentValues?): Uri? = null
    override fun delete(uri: Uri, s: String?, a: Array<String>?): Int = 0
    override fun update(uri: Uri, v: ContentValues?, s: String?, a: Array<String>?): Int = 0

    companion object {
        private const val INFLATING = 0
        private const val MEASURING = 1
        private const val READY = 2
        private const val CANCELLED = 3
        /** Max time onCreate waits if prewarm is still inflating/measuring. */
        private const val MEASURE_WAIT_MS = 35L
        private val started = AtomicBoolean(false)
        private val state = AtomicInteger(INFLATING)
        private val done = CountDownLatch(1)
        private val ctxReady = CountDownLatch(1)
        @Volatile private var earlyCtx: Context? = null
        @Volatile private var tree: View? = null
        @Volatile private var wrapper: MutableContextWrapper? = null
        @Volatile var preappliedTop: Int = -1
            private set
        @Volatile var preappliedBottom: Int = -1
            private set

        /**
         * Called from SplashComponentFactory.instantiateApplication (API 28+)
         * before OEM/provider init so thread creation + classloading overlap
         * with bindApplication.
         */
        fun startEarly(cl: ClassLoader) {
            if (!started.compareAndSet(false, true)) return
            Thread({
                try {
                    Process.setThreadPriority(Process.THREAD_PRIORITY_URGENT_DISPLAY)
                    // Pre-init common view & drawable classes while waiting for attachBaseContext.
                    Class.forName("android.view.LayoutInflater", true, cl)
                    Class.forName("android.widget.FrameLayout", true, cl)
                    Class.forName("android.widget.LinearLayout", true, cl)
                    Class.forName("android.widget.TextView", true, cl)
                    Class.forName("android.widget.ProgressBar", true, cl)
                    Class.forName("android.widget.Space", true, cl)
                    Class.forName("android.graphics.Typeface", true, cl)
                    Class.forName("android.graphics.drawable.GradientDrawable", true, cl)
                    Class.forName("android.graphics.drawable.LayerDrawable", true, cl)
                    Class.forName("android.graphics.drawable.ClipDrawable", true, cl)
                    ctxReady.await(200, TimeUnit.MILLISECONDS)
                    val app = earlyCtx ?: return@Thread
                    inflateAndMeasure(app)
                } catch (_: Throwable) {
                    state.set(CANCELLED)
                } finally {
                    done.countDown()
                }
            }, "splash-prewarm").start()
        }

        fun provideContext(app: Context) {
            val appCtx = app.applicationContext ?: app
            earlyCtx = appCtx
            ctxReady.countDown()
            if (started.compareAndSet(false, true)) {
                Thread({
                    try {
                        Process.setThreadPriority(Process.THREAD_PRIORITY_URGENT_DISPLAY)
                        inflateAndMeasure(appCtx)
                    } catch (_: Throwable) {
                        state.set(CANCELLED)
                    } finally {
                        done.countDown()
                    }
                }, "splash-prewarm").start()
            }
        }

        private fun start(app: Context) {
            provideContext(app)
        }

        private fun inflateAndMeasure(app: Context) {
            val w = MutableContextWrapper(ContextThemeWrapper(app, R.style.CustomSplashTheme))
            val root = LayoutInflater.from(app).cloneInContext(w)
                .inflate(R.layout.activity_splash, FrameLayout(w), false)
            SplashViews.applyScaleTags(app, root)
            if (!state.compareAndSet(INFLATING, MEASURING)) return
            val dm = app.resources.displayMetrics
            if (android.os.Build.VERSION.SDK_INT >= android.os.Build.VERSION_CODES.R) {
                try {
                    val wm = app.getSystemService(android.view.WindowManager::class.java)
                    val sb = wm.currentWindowMetrics.windowInsets
                        .getInsetsIgnoringVisibility(android.view.WindowInsets.Type.systemBars())
                    SplashViews.applyInsetsToTree(app, root, sb.top, sb.bottom)
                    preappliedTop = sb.top
                    preappliedBottom = sb.bottom
                } catch (_: Throwable) {
                }
            }
            val wSpec = View.MeasureSpec.makeMeasureSpec(dm.widthPixels, View.MeasureSpec.EXACTLY)
            val hSpec = View.MeasureSpec.makeMeasureSpec(dm.heightPixels, View.MeasureSpec.EXACTLY)
            root.measure(wSpec, hSpec)
            root.layout(0, 0, dm.widthPixels, dm.heightPixels)
            wrapper = w
            tree = root
            state.compareAndSet(MEASURING, READY)
            done.countDown()
            // Pre-warm RenderThread, EGLContext, Skia ShaderCache (CircularRRectOp + AtlasTextOp),
            // and GPU font glyph atlas off the critical path while main thread waits for VSync.
            prewarmGpu(app)
        }

        private fun prewarmGpu(app: Context) {
            if (android.os.Build.VERSION.SDK_INT >= android.os.Build.VERSION_CODES.Q) {
                try {
                    val ir = android.media.ImageReader.newInstance(
                        64, 64, android.graphics.PixelFormat.RGBA_8888, 1
                    )
                    val hr = android.graphics.HardwareRenderer()
                    hr.setSurface(ir.surface)
                    val rn = android.graphics.RenderNode("prewarm")
                    rn.setPosition(0, 0, 64, 64)
                    val canvas = rn.beginRecording(64, 64)
                    val paint = android.graphics.Paint(android.graphics.Paint.ANTI_ALIAS_FLAG)
                    paint.color = 0xFFFAF8FF.toInt()
                    canvas.drawRect(0f, 0f, 64f, 64f, paint)
                    paint.color = 0xFF425E91.toInt()
                    canvas.drawRoundRect(2f, 2f, 62f, 30f, 10f, 10f, paint)
                    paint.isSubpixelText = true
                    paint.textSize = 14f * app.resources.displayMetrics.density
                    canvas.drawText("0123456789%AaBbCcDdEeFfGgHhIiJjKkLlMmNnOoPpQqRrSsTtUuVvWwXxYyZz.", 2f, 44f, paint)
                    paint.typeface = android.graphics.Typeface.create("sans-serif-medium", android.graphics.Typeface.NORMAL)
                    canvas.drawText("Set Progress Hide Native Splash", 2f, 58f, paint)
                    rn.endRecording()
                    hr.setContentRoot(rn)
                    hr.createRenderRequest().setWaitForPresent(false).syncAndDraw()
                    hr.destroy()
                    ir.close()
                    return
                } catch (_: Throwable) {
                }
            }
            val dpy = EGL14.eglGetDisplay(EGL14.EGL_DEFAULT_DISPLAY)
            if (dpy != EGL14.EGL_NO_DISPLAY) {
                val ver = IntArray(2)
                EGL14.eglInitialize(dpy, ver, 0, ver, 1)
            }
        }

        /**
         * Returns the pre-built tree rebound to [activity], or null when the
         * caller must inflate itself. Never blocks on work that has not reached
         * the measure pass, so a starved worker can not delay the first frame.
         */
        fun take(activity: Context): View? {
            android.os.Trace.beginSection("SplashPrewarm.take state=" + state.get())
            try {
                return takeInner(activity)
            } finally {
                android.os.Trace.endSection()
            }
        }

        private fun takeInner(activity: Context): View? {
            if (!started.get()) return null
            val s = state.get()
            if (s == INFLATING || s == MEASURING) {
                done.await(MEASURE_WAIT_MS, TimeUnit.MILLISECONDS)
            }
            if (!state.compareAndSet(READY, CANCELLED)) {
                state.set(CANCELLED)
                return null
            }
            val root = tree ?: return null
            val w = wrapper ?: return null
            tree = null
            wrapper = null
            w.baseContext = activity
            return root
        }
    }
}

/** View-tree helpers shared by SplashActivity and SplashPrewarm (no Activity state). */
internal object SplashViews {
    private var screenUtilChecked = false
    private var screenUtilSw = 1f
    private var screenUtilSh = 1f

    fun realMetrics(ctx: Context): DisplayMetrics {
        val real = DisplayMetrics()
        val dm = ctx.getSystemService(DisplayManager::class.java)
        @Suppress("DEPRECATION")
        dm.getDisplay(Display.DEFAULT_DISPLAY).getRealMetrics(real)
        return real
    }

    @Synchronized
    fun screenScale(ctx: Context, kind: String?): Float {
        if (kind == null || kind == "-") return 1f
        if (!screenUtilChecked) {
            screenUtilChecked = true
            val res = ctx.resources
            val id = res.getIdentifier("splash_screenutil", "array", ctx.packageName)
            if (id != 0) {
                val spec = res.getStringArray(id)
                if (spec.size >= 2) {
                    val density = res.displayMetrics.density
                    val real = realMetrics(ctx)
                    screenUtilSw = (real.widthPixels / density) / spec[0].toFloat()
                    screenUtilSh = (real.heightPixels / density) / spec[1].toFloat()
                }
            }
        }
        return when (kind) {
            "w" -> screenUtilSw
            "h" -> screenUtilSh
            else -> if (screenUtilSw < screenUtilSh) screenUtilSw else screenUtilSh
        }
    }

    fun applyScaleTags(ctx: Context, view: View) {
        val tag = view.tag as? String
        if (tag != null && tag.startsWith("sc|")) {
            val density = ctx.resources.displayMetrics.density
            val lp = view.layoutParams
            val margins = lp as? ViewGroup.MarginLayoutParams
            var pl = view.paddingLeft
            var pt = view.paddingTop
            var pr = view.paddingRight
            var pb = view.paddingBottom
            var lmTop = 0
            var lmBottom = 0
            var lpDirty = false
            var padDirty = false
            for (entry in tag.substring(3).split(";")) {
                val parts = entry.split(":")
                if (parts.size < 3) continue
                val base = parts[2].toFloat()
                val scaled = base * screenScale(ctx, parts[1])
                val px = Math.round(scaled * density)
                when (parts[0]) {
                    "fs" -> (view as? TextView)?.let { it.setTextSize(android.util.TypedValue.COMPLEX_UNIT_SP, scaled); it.paint.isSubpixelText = true; it.paint.isLinearText = true }
                    "lm" -> (view as? TextView)?.let {
                        val lh = Math.round(it.textSize * base)
                        it.setLineHeight(lh)
                        val fm = it.paint.fontMetricsInt
                        val e = lh - (fm.descent - fm.ascent)
                        lmTop = e / 2
                        lmBottom = e - e / 2
                    }
                    "ls" -> (view as? TextView)?.let { it.letterSpacing = base * density / it.textSize }
                    "w" -> if (lp != null) { lp.width = px; lpDirty = true }
                    "h" -> if (lp != null) { lp.height = px; lpDirty = true }
                    "ml" -> if (margins != null) { margins.leftMargin = px; lpDirty = true }
                    "mt" -> if (margins != null) { margins.topMargin = px; lpDirty = true }
                    "mr" -> if (margins != null) { margins.rightMargin = px; lpDirty = true }
                    "mb" -> if (margins != null) { margins.bottomMargin = px; lpDirty = true }
                    "pl" -> { pl = px; padDirty = true }
                    "pt" -> { pt = px; padDirty = true }
                    "pr" -> { pr = px; padDirty = true }
                    "pb" -> { pb = px; padDirty = true }
                    "cr" -> ((view.background?.mutate()) as? android.graphics.drawable.GradientDrawable)?.cornerRadius = scaled * density
                }
            }
            if (margins != null && (lmTop != 0 || lmBottom != 0)) {
                margins.topMargin += lmTop
                margins.bottomMargin += lmBottom
                lpDirty = true
            }
            if (lpDirty && lp != null) view.layoutParams = lp
            if (padDirty) view.setPadding(pl, pt, pr, pb)
        }
        if (view is TextView) {
            view.paint.isSubpixelText = true
        }
        if (view is ViewGroup) {
            for (i in 0 until view.childCount) applyScaleTags(ctx, view.getChildAt(i))
        }
    }

    fun applyInsetsToTree(ctx: Context, root: View, sysTop: Int, sysBottom: Int) {
        val res = ctx.resources
        val pkg = ctx.packageName
        val density = res.displayMetrics.density
        for (rule in res.getStringArray(R.array.splash_pos_rules)) {
            val parts = rule.split("|")
            if (parts.size < 6) continue
            val viewId = res.getIdentifier(parts[0], "id", pkg)
            if (viewId == 0) continue
            val posView = root.findViewById<View>(viewId) ?: continue
            val lp = posView.layoutParams as? FrameLayout.LayoutParams ?: continue
            when (parts[1]) {
                "rel" -> {
                    val rel = parts[2].toFloatOrNull() ?: 0f
                    val off = parts[3].toFloatOrNull() ?: 0f
                    lp.topMargin = (res.displayMetrics.heightPixels * rel + (off * density * screenScale(ctx, parts.getOrNull(6)))).toInt()
                }
                "top" -> {
                    val dp = parts[2].toIntOrNull() ?: 0
                    lp.topMargin = sysTop + (dp * density * screenScale(ctx, parts.getOrNull(6))).toInt()
                }
            }
            if (parts[4] == "1") {
                val bDp = parts[5].toIntOrNull() ?: 0
                lp.bottomMargin = sysBottom + (bDp * density * screenScale(ctx, parts.getOrNull(7))).toInt()
            }
            posView.layoutParams = lp
        }
        for (idName in res.getStringArray(R.array.splash_safe_ids)) {
            val viewId = res.getIdentifier(idName, "id", pkg)
            if (viewId == 0) continue
            val v = root.findViewById<View>(viewId) ?: continue
            val bottomPad = if (v.layoutParams?.height == ViewGroup.LayoutParams.WRAP_CONTENT) 0 else sysBottom
            v.setPadding(0, sysTop, 0, bottomPad)
        }
    }
}
