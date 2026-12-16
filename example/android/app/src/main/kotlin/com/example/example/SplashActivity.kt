package com.example.example

import android.animation.ValueAnimator
import android.app.Activity
import android.content.Intent
import android.graphics.Color
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import android.view.View
import android.view.ViewGroup
import android.view.WindowInsets
import android.widget.FrameLayout
import android.widget.ProgressBar
import android.widget.TextView
import io.flutter.embedding.android.FlutterTextureView
import io.flutter.embedding.android.FlutterView
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.FlutterShellArgs
import io.flutter.embedding.engine.FlutterEngineCache
import io.flutter.embedding.engine.dart.DartExecutor
import io.flutter.embedding.engine.renderer.FlutterUiDisplayListener
import io.flutter.plugin.common.MethodChannel
import kotlin.math.exp
import kotlin.math.max
import kotlin.math.min

class SplashActivity : Activity() {

    companion object {
        const val ENGINE_ID = "splash_engine"
        const val TARGET_ACTIVITY = "com.example.example.MainActivity"
        const val CHANNEL = "com.example.example/splash"
        const val MIN_SPLASH_DURATION_MS = 0L
        const val MAX_TIMEOUT_MS = 8000L
        const val REVEAL_MS = 150L
        const val NATIVE_PROGRESS_MAX = 100
        const val DEBUG_HOLD = false
        const val BLUR_FADE_MS = 0L
        const val CONTENT_POLL_MS = 50L
        const val CONTENT_MAX_WAIT_MS = 11000L
        const val PREWARM_ENABLED = true
        const val DEFER_APP_STARTUP = true
        @Volatile
        private var engineBooted = false
    }

    private interface EngineHandle {
        fun isContentReady(): Boolean
        fun dispatchProgress(pct: Int)
        fun clearChannel()
        fun detach()
    }

    private var splashContent: View? = null
    private var progressBar: ProgressBar? = null
    private var percentText: TextView? = null
    private var engineHost: EngineHandle? = null
    private var progressTicker: ValueAnimator? = null
    private var currentProgress = 0f
    private var targetProgress = min(8500f, NATIVE_PROGRESS_MAX * 100f)
    private var lastFrameMs = 0L
    private var lastSentPercent = -1
    private val handler = Handler(Looper.getMainLooper())

    private var minDurationElapsed = false
    private var flutterReady = false
    private var hasTransitioned = false
    private var isPreviewFrozen = false

    override fun onCreate(savedInstanceState: Bundle?) {
        // Theme uses windowIsTranslucent=true to suppress StartingWindow, but as soon
        // as SplashActivity is created, mark its surface OPAQUE so SurfaceFlinger skips
        // alpha-blending the Launcher layer underneath, and tell ATMS it occludes parent.
        window.setFormat(android.graphics.PixelFormat.OPAQUE)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            window.setDecorFitsSystemWindows(false)
        }
        super.onCreate(savedInstanceState)
        val isDebug = (applicationInfo.flags and android.content.pm.ApplicationInfo.FLAG_DEBUGGABLE) != 0
        val frozenRaw = if (isDebug) intent.getIntExtra("splash_preview_percent", -1) else -1
        if (engineBooted && !(DEBUG_HOLD && isDebug) && frozenRaw < 0 && SplashWarmCheck.hasRunningEngine(ENGINE_ID)) {
            startActivity(Intent().setClassName(this, TARGET_ACTIVITY))
            overridePendingTransition(0, 0)
            finish()
            return
        }
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.R) {
            @Suppress("DEPRECATION")
            window.decorView.systemUiVisibility = (
                View.SYSTEM_UI_FLAG_LAYOUT_STABLE or
                    View.SYSTEM_UI_FLAG_LAYOUT_FULLSCREEN or
                    View.SYSTEM_UI_FLAG_LAYOUT_HIDE_NAVIGATION
                )
        }
        if (window.statusBarColor != Color.TRANSPARENT) {
            window.statusBarColor = Color.TRANSPARENT
        }
        if (window.navigationBarColor != Color.TRANSPARENT) {
            window.navigationBarColor = Color.TRANSPARENT
        }

        // Cold start: SplashPrewarm usually built and measured this tree on a
        // worker thread while the main thread waited on system_server.
        val prewarmed = SplashPrewarm.take(this)
        if (prewarmed != null) {
            setContentView(prewarmed, prewarmed.layoutParams)
        } else {
            setContentView(R.layout.activity_splash)
        }
        val container = findViewById<FrameLayout>(android.R.id.content)
        val content = findViewById<View>(R.id.splash_root) ?: container.getChildAt(0)
        splashContent = content
        if (prewarmed == null) SplashViews.applyScaleTags(this, content)
        applyPositionedMetrics(
            if (prewarmed != null) SplashPrewarm.preappliedTop else -1,
            if (prewarmed != null) SplashPrewarm.preappliedBottom else -1
        )

        progressBar = findViewById(R.id.splash_progress_bar)
        percentText = findViewById(R.id.splash_percent_text)

        if (DEBUG_HOLD && isDebug) {
            container.addView(android.widget.TextView(this).apply {
                text = "NATIVE"
                textSize = 40f
                setTextColor(android.graphics.Color.MAGENTA)
                gravity = android.view.Gravity.CENTER
            }, android.widget.FrameLayout.LayoutParams(-1, -1))
        }
        if (frozenRaw >= 0) {
            isPreviewFrozen = true
            val frozen = min(frozenRaw.coerceIn(0, 100), NATIVE_PROGRESS_MAX)
            targetProgress = frozen * 100f
            currentProgress = targetProgress
            progressBar?.progress = targetProgress.toInt()
            percentText?.text = "$frozen%"
            applyFrostedBlurBackdrops()
            content.post { loadFullImages() }
            return
        }

        // Start Flutter, progress ticker, and full images only after frame 1 is
        // drawn/committed, keeping URGENT_DISPLAY priority for Frame 1 traversal & draw.
        applyFrostedBlurBackdrops()
        android.view.Choreographer.getInstance().postFrameCallback {
            handler.post {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                    setTranslucent(false)
                }
                try {
                    android.os.Process.setThreadPriority(android.os.Process.THREAD_PRIORITY_DEFAULT)
                } catch (_: Throwable) {
                }
                initDeferredAppStartup()
                startProgressTicker()
                loadFullImages()
                if (BLUR_FADE_MS > 0) {
                    handler.postDelayed({ startEngine(container) }, BLUR_FADE_MS)
                } else {
                    startEngine(container)
                }
            }
        }

        handler.postDelayed({
            minDurationElapsed = true
            tryTransition()
        }, MIN_SPLASH_DURATION_MS)

        handler.postDelayed({
            if (DEBUG_HOLD && (applicationInfo.flags and android.content.pm.ApplicationInfo.FLAG_DEBUGGABLE) != 0) return@postDelayed
            if (!hasTransitioned) {
                hasTransitioned = true
                switchToTarget()
            }
        }, MAX_TIMEOUT_MS)
    }

    private fun initDeferredAppStartup() {
        if (!DEFER_APP_STARTUP) return
        try {
            val appInitCls = Class.forName("androidx.startup.AppInitializer")
            val getInstance = appInitCls.getMethod("getInstance", android.content.Context::class.java)
            val initComp = appInitCls.getMethod("initializeComponent", Class::class.java)
            val initializer = getInstance.invoke(null, applicationContext)
            var discovered = false
            try {
                val flags = android.content.pm.PackageManager.GET_META_DATA or
                    android.content.pm.PackageManager.MATCH_DISABLED_COMPONENTS
                val cn = android.content.ComponentName(
                    packageName,
                    "androidx.startup.InitializationProvider"
                )
                val info = packageManager.getProviderInfo(cn, flags)
                val meta = info.metaData
                if (meta != null) {
                    for (key in meta.keySet()) {
                        if (meta.getString(key) == "androidx.startup") {
                            discovered = true
                            try {
                                initComp.invoke(initializer, Class.forName(key))
                            } catch (_: Throwable) {
                            }
                        }
                    }
                }
            } catch (_: Throwable) {
            }
            if (!discovered) {
                val candidates = arrayOf(
                    "androidx.lifecycle.ProcessLifecycleInitializer",
                    "androidx.profileinstaller.ProfileInstallerInitializer",
                    "androidx.work.WorkManagerInitializer",
                    "androidx.emoji2.text.EmojiCompatInitializer"
                )
                for (name in candidates) {
                    try {
                        initComp.invoke(initializer, Class.forName(name))
                    } catch (_: Throwable) {
                    }
                }
            }
        } catch (_: Throwable) {
        }
    }

    private fun startEngine(container: FrameLayout) {
        if (isFinishing || hasTransitioned) return
        val host = SplashEngineHost(this)
        engineHost = host
        host.start(container)
    }

    internal fun onEngineProgress(percent: Int) {
        updateProgress(percent)
    }

    internal fun onEngineFlutterReady() {
        flutterReady = true
        tryTransition()
    }

    private fun loadFullImages() {
        for (rule in resources.getStringArray(R.array.splash_blur_images)) {
            val parts = rule.split("|")
            if (parts.size < 2) continue
            val viewId = resources.getIdentifier(parts[0], "id", packageName)
            val resId = resources.getIdentifier(parts[1], "drawable", packageName)
            if (viewId == 0 || resId == 0) continue
            val imageView = findViewById<android.widget.ImageView>(viewId) ?: continue
            val bitmap = android.graphics.BitmapFactory.decodeResource(resources, resId)
                ?: continue
            val from = imageView.drawable
            val to = android.graphics.drawable.BitmapDrawable(resources, bitmap)
            if (from == null || BLUR_FADE_MS <= 0) {
                imageView.setImageDrawable(to)
            } else {
                val fade = android.graphics.drawable.TransitionDrawable(arrayOf(from, to))
                imageView.setImageDrawable(fade)
                fade.startTransition(BLUR_FADE_MS.toInt())
            }
        }
    }

    private fun gaussianBlur(src: android.graphics.Bitmap, sigma: Float): android.graphics.Bitmap {
        val w = src.width
        val h = src.height
        var a = IntArray(w * h)
        src.getPixels(a, 0, w, 0, 0, w, h)
        var b = IntArray(w * h)
        val n = 3
        val wIdeal = Math.sqrt(12.0 * sigma * sigma / n + 1.0)
        var wl = Math.floor(wIdeal).toInt()
        if (wl % 2 == 0) wl--
        val wu = wl + 2
        val mIdeal = (12.0 * sigma * sigma - n * wl * wl - 4.0 * n * wl - 3.0 * n) / (-4.0 * wl - 4.0)
        val m = Math.round(mIdeal).toInt()
        for (i in 0 until n) {
            val r = ((if (i < m) wl else wu) - 1) / 2
            boxPass(a, b, w, h, r, true)
            boxPass(b, a, w, h, r, false)
        }
        val out = android.graphics.Bitmap.createBitmap(w, h, android.graphics.Bitmap.Config.ARGB_8888)
        out.setPixels(a, 0, w, 0, 0, w, h)
        return out
    }

    private fun boxPass(src: IntArray, dst: IntArray, w: Int, h: Int, r: Int, horizontal: Boolean) {
        val len = if (horizontal) w else h
        val lines = if (horizontal) h else w
        val d = 2 * r + 1
        for (l in 0 until lines) {
            fun idx(k: Int): Int {
                val c = k.coerceIn(0, len - 1)
                return if (horizontal) l * w + c else c * w + l
            }
            var sr = 0
            var sg = 0
            var sb = 0
            for (k in -r..r) {
                val p = src[idx(k)]
                sr += (p shr 16) and 0xFF
                sg += (p shr 8) and 0xFF
                sb += p and 0xFF
            }
            for (k in 0 until len) {
                dst[idx(k)] = (0xFF shl 24) or ((sr / d) shl 16) or ((sg / d) shl 8) or (sb / d)
                val add = src[idx(k + r + 1)]
                val rem = src[idx(k - r)]
                sr += ((add shr 16) and 0xFF) - ((rem shr 16) and 0xFF)
                sg += ((add shr 8) and 0xFF) - ((rem shr 8) and 0xFF)
                sb += (add and 0xFF) - (rem and 0xFF)
            }
        }
    }

    private fun applyFrostedBlurBackdrops() {
        val blurId = resources.getIdentifier("splash_blur_0", "id", packageName)
        if (blurId == 0) return
        val root = findViewById<android.view.ViewGroup>(android.R.id.content).getChildAt(0) ?: return
        val work = Runnable work@{
            if (blurId == 0) return@work
            val blurView = findViewById<android.view.ViewGroup>(blurId) ?: return@work
            if (blurView.width <= 0 || blurView.height <= 0) return@work
            blurView.visibility = android.view.View.INVISIBLE
            val full = android.graphics.Bitmap.createBitmap(
                root.width, root.height, android.graphics.Bitmap.Config.ARGB_8888
            )
            val c = android.graphics.Canvas(full)
            root.draw(c)
            blurView.visibility = android.view.View.VISIBLE

            val locRoot = IntArray(2)
            val locBlur = IntArray(2)
            root.getLocationOnScreen(locRoot)
            blurView.getLocationOnScreen(locBlur)
            val left = (locBlur[0] - locRoot[0]).coerceIn(0, full.width - 1)
            val top = (locBlur[1] - locRoot[1]).coerceIn(0, full.height - 1)
            val cropW = blurView.width.coerceAtMost(full.width - left)
            val cropH = blurView.height.coerceAtMost(full.height - top)
            if (cropW <= 0 || cropH <= 0) {
                full.recycle()
                return@work
            }
            val sigmaDp = (blurView.tag as? String)?.toFloatOrNull() ?: 16f
            val margin = (sigmaDp * resources.displayMetrics.density * 1.5f).toInt()
            val eLeft = (left - margin).coerceAtLeast(0)
            val eTop = (top - margin).coerceAtLeast(0)
            val eRight = (left + cropW + margin).coerceAtMost(full.width)
            val eBottom = (top + cropH + margin).coerceAtMost(full.height)
            val eW = eRight - eLeft
            val eH = eBottom - eTop
            val cropped = android.graphics.Bitmap.createBitmap(full, eLeft, eTop, eW, eH)
            full.recycle()
            var small = cropped
            for (i in 0 until 3) {
                val next = android.graphics.Bitmap.createScaledBitmap(
                    small, (small.width / 2).coerceAtLeast(1), (small.height / 2).coerceAtLeast(1), true
                )
                if (small !== cropped) small.recycle()
                small = next
            }
            val blurredSmall = gaussianBlur(small, sigmaDp * resources.displayMetrics.density / 8f)
            if (small !== cropped) small.recycle()
            val blurredFull = android.graphics.Bitmap.createScaledBitmap(blurredSmall, eW, eH, true)
            blurredSmall.recycle()
            cropped.recycle()
            val blurred = android.graphics.Bitmap.createBitmap(blurredFull, left - eLeft, top - eTop, cropW, cropH)
            blurredFull.recycle()

            val radiusPx = cardRadiusDp(blurView) * resources.displayMetrics.density
            val rounded = android.graphics.Bitmap.createBitmap(
                cropW, cropH, android.graphics.Bitmap.Config.ARGB_8888
            )
            val rc = android.graphics.Canvas(rounded)
            val paint = android.graphics.Paint(android.graphics.Paint.ANTI_ALIAS_FLAG)
            paint.colorFilter = android.graphics.LightingColorFilter(0xFFFFFF, 0x040404)
            paint.shader = android.graphics.BitmapShader(
                blurred,
                android.graphics.Shader.TileMode.CLAMP,
                android.graphics.Shader.TileMode.CLAMP
            )
            rc.drawRoundRect(
                android.graphics.RectF(0f, 0f, cropW.toFloat(), cropH.toFloat()),
                radiusPx,
                radiusPx,
                paint
            )
            blurred.recycle()
            val bgImage = android.widget.ImageView(this).apply {
                setImageBitmap(rounded)
                scaleType = android.widget.ImageView.ScaleType.FIT_XY
                layoutParams = android.widget.FrameLayout.LayoutParams(
                    android.widget.FrameLayout.LayoutParams.MATCH_PARENT,
                    android.widget.FrameLayout.LayoutParams.MATCH_PARENT
                )
            }
            blurView.addView(bgImage, 0)
        }
        root.viewTreeObserver.addOnPreDrawListener(
            object : android.view.ViewTreeObserver.OnPreDrawListener {
                override fun onPreDraw(): Boolean {
                    root.viewTreeObserver.removeOnPreDrawListener(this)
                    work.run()
                    return false
                }
            }
        )
    }

    private fun cardRadiusDp(v: android.view.ViewGroup): Float {
        for (i in 0 until v.childCount) {
            val tag = v.getChildAt(i).tag as? String ?: continue
            val m = Regex("cr:[a-z]:([0-9.]+)").find(tag) ?: continue
            return m.groupValues[1].toFloatOrNull() ?: 38f
        }
        return 38f
    }

    private fun applyPositionedMetrics(preTop: Int = -1, preBottom: Int = -1) {
        val posRules = resources.getStringArray(R.array.splash_pos_rules)
        val safeIds = resources.getStringArray(R.array.splash_safe_ids)
        if (posRules.isEmpty() && safeIds.isEmpty()) return

        val root = findViewById<View>(R.id.splash_root) ?: return
        val density = resources.displayMetrics.density
        val resolvedPos = posRules.mapNotNull { rule ->
            val parts = rule.split("|")
            if (parts.size < 6) return@mapNotNull null
            val viewId = resources.getIdentifier(parts[0], "id", packageName)
            if (viewId == 0) return@mapNotNull null
            val posView = findViewById<View>(viewId) ?: return@mapNotNull null
            parts to posView
        }
        val resolvedSafe = safeIds.mapNotNull { idName ->
            val viewId = resources.getIdentifier(idName, "id", packageName)
            if (viewId == 0) null else findViewById<View>(viewId)
        }

        var lastTop = preTop
        var lastBottom = preBottom
        fun applyInsets(sysTop: Int, sysBottom: Int) {
            if (sysTop == lastTop && sysBottom == lastBottom) return
            lastTop = sysTop
            lastBottom = sysBottom
            for ((parts, posView) in resolvedPos) {
                val lp = posView.layoutParams as FrameLayout.LayoutParams
                when (parts[1]) {
                    "rel" -> {
                        val rel = parts[2].toFloatOrNull() ?: 0f
                        val off = parts[3].toFloatOrNull() ?: 0f
                        lp.topMargin = (resources.displayMetrics.heightPixels * rel + (off * density * SplashViews.screenScale(this, parts.getOrNull(6)))).toInt()
                    }
                    "top" -> {
                        val dp = parts[2].toIntOrNull() ?: 0
                        lp.topMargin = sysTop + (dp * density * SplashViews.screenScale(this, parts.getOrNull(6))).toInt()
                    }
                }
                if (parts[4] == "1") {
                    val bDp = parts[5].toIntOrNull() ?: 0
                    lp.bottomMargin = sysBottom + (bDp * density * SplashViews.screenScale(this, parts.getOrNull(7))).toInt()
                }
                posView.layoutParams = lp
            }
            for (v in resolvedSafe) {
                val bottomPad = if (v.layoutParams?.height == ViewGroup.LayoutParams.WRAP_CONTENT) 0 else sysBottom
                v.setPadding(0, sysTop, 0, bottomPad)
            }
        }

        // Apply system bar insets synchronously on API 30+ to avoid a second layout pass on frame 1.
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            val sb = windowManager.currentWindowMetrics.windowInsets
                .getInsetsIgnoringVisibility(WindowInsets.Type.systemBars())
            applyInsets(sb.top, sb.bottom)
        }

        root.setOnApplyWindowInsetsListener { _, insets ->
            val sysTop = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                insets.getInsets(WindowInsets.Type.systemBars()).top
            } else {
                @Suppress("DEPRECATION")
                insets.systemWindowInsetTop
            }
            val sysBottom = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                insets.getInsets(WindowInsets.Type.systemBars()).bottom
            } else {
                @Suppress("DEPRECATION")
                insets.systemWindowInsetBottom
            }
            applyInsets(sysTop, sysBottom)
            insets
        }
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.R) {
            root.requestApplyInsets()
        }
    }

    private fun startProgressTicker() {
        val bar = progressBar
        lastFrameMs = SystemClock.uptimeMillis()
        val ticker = ValueAnimator.ofFloat(0f, 1f)
        ticker.duration = 1000L
        ticker.repeatCount = ValueAnimator.INFINITE
        ticker.addUpdateListener {
            val now = SystemClock.uptimeMillis()
            val dt = ((now - lastFrameMs).coerceIn(1L, 50L)) / 1000f
            lastFrameMs = now
            if (currentProgress < targetProgress) {
                val rate = if (flutterReady) 10.0f else 1.4f
                val step = (targetProgress - currentProgress) * (1f - exp(-rate * dt))
                val minStep = (if (flutterReady) 4500f else 900f) * dt
                currentProgress = min(targetProgress, currentProgress + max(step, minStep))
                bar?.progress = currentProgress.toInt()
                val pct = (currentProgress / 100f).toInt()
                percentText?.text = "$pct%"
                dispatchProgress(pct)
            }
        }
        progressTicker = ticker
        ticker.start()
    }

    private fun dispatchProgress(pct: Int) {
        if (pct != lastSentPercent) {
            lastSentPercent = pct
            engineHost?.dispatchProgress(pct)
        }
    }

    private fun updateProgress(percent: Int) {
        if (isPreviewFrozen) return
        val scaled = min(percent.coerceIn(0, 100), NATIVE_PROGRESS_MAX) * 100f
        if (scaled > targetProgress) {
            targetProgress = scaled
        }
    }

    private fun tryTransition() {
        if (DEBUG_HOLD && (applicationInfo.flags and android.content.pm.ApplicationInfo.FLAG_DEBUGGABLE) != 0) return
        if (isPreviewFrozen || !flutterReady || !minDurationElapsed || hasTransitioned) return
        hasTransitioned = true
        progressTicker?.cancel()
        progressBar?.progress = NATIVE_PROGRESS_MAX * 100
        percentText?.text = "$NATIVE_PROGRESS_MAX%"
        dispatchProgress(NATIVE_PROGRESS_MAX)
        val content = splashContent
        if (content == null) {
            window.decorView.post { switchToTarget() }
            return
        }
        // Reveal the Flutter UI that is already rendering behind the splash,
        // then hand the engine over to the main activity.
        val deadline = SystemClock.uptimeMillis() + CONTENT_MAX_WAIT_MS
        val poll = object : Runnable {
            override fun run() {
                if (isFinishing) return
                if (isFlutterContentReady() || SystemClock.uptimeMillis() >= deadline) {
                    content.animate()
                        .alpha(0f)
                        .setDuration(REVEAL_MS)
                        .withEndAction { switchToTarget() }
                        .start()
                } else {
                    handler.postDelayed(this, CONTENT_POLL_MS)
                }
            }
        }
        poll.run()
    }

    private fun isFlutterContentReady(): Boolean {
        return engineHost?.isContentReady() ?: true
    }

    private fun switchToTarget() {
        if (isFinishing) return
        progressTicker?.cancel()
        handler.removeCallbacksAndMessages(null)
        engineHost?.clearChannel()
        startActivity(Intent().setClassName(this, TARGET_ACTIVITY))
        detachFlutterView()
        overridePendingTransition(0, 0)
        finish()
    }

    private fun detachFlutterView() {
        val host = engineHost ?: return
        engineHost = null
        host.detach()
    }

    override fun onDestroy() {
        detachFlutterView()
        progressTicker?.cancel()
        handler.removeCallbacksAndMessages(null)
        super.onDestroy()
    }

    private object SplashWarmCheck {
        fun hasRunningEngine(engineId: String): Boolean {
            val existing = FlutterEngineCache.getInstance().get(engineId) ?: return false
            return existing.dartExecutor.isExecutingDart
        }
    }

    private class SplashEngineHost(private val activity: SplashActivity) : EngineHandle {
        private var flutterView: FlutterView? = null
        private var textureView: FlutterTextureView? = null
        private var splashChannel: MethodChannel? = null

        private val uiListener = object : FlutterUiDisplayListener {
            override fun onFlutterUiDisplayed() {
                activity.onEngineFlutterReady()
            }

            override fun onFlutterUiNoLongerDisplayed() {}
        }

        fun start(container: FrameLayout) {
            engineBooted = true
            val cache = FlutterEngineCache.getInstance()
            val engine = cache.get(ENGINE_ID) ?: FlutterEngine(activity, FlutterShellArgs.fromIntent(activity.intent).toArray()).also {
                it.dartExecutor.executeDartEntrypoint(
                    DartExecutor.DartEntrypoint.createDefault()
                )
                cache.put(ENGINE_ID, it)
            }

            val tv = FlutterTextureView(activity)
            textureView = tv
            val view = FlutterView(activity, tv)
            container.addView(
                view,
                0,
                FrameLayout.LayoutParams(
                    FrameLayout.LayoutParams.MATCH_PARENT,
                    FrameLayout.LayoutParams.MATCH_PARENT,
                ),
            )
            view.addOnFirstFrameRenderedListener(uiListener)
            view.attachToFlutterEngine(engine)
            engine.lifecycleChannel.appIsResumed()
            activity.window.decorView.requestApplyInsets()
            view.requestApplyInsets()
            flutterView = view

            val channel = MethodChannel(engine.dartExecutor.binaryMessenger, CHANNEL)
            splashChannel = channel
            channel.setMethodCallHandler { call, result ->
                when (call.method) {
                    "setProgress" -> {
                        activity.onEngineProgress((call.arguments as? Int) ?: 0)
                        result.success(null)
                    }
                    "hideSplash" -> {
                        activity.onEngineFlutterReady()
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
        }

        override fun isContentReady(): Boolean {
            val tv = textureView ?: return true
            if (!tv.isAvailable) return false
            val bmp = tv.getBitmap(32, 64) ?: return false
            var dark = 0
            val total = bmp.width * bmp.height
            for (y in 0 until bmp.height) {
                for (x in 0 until bmp.width) {
                    val c = bmp.getPixel(x, y)
                    if (Color.alpha(c) < 16 || (Color.red(c) + Color.green(c) + Color.blue(c)) < 30) dark++
                }
            }
            bmp.recycle()
            return dark * 100 < total * 50
        }

        override fun dispatchProgress(pct: Int) {
            splashChannel?.invokeMethod("onProgress", pct)
        }

        override fun clearChannel() {
            splashChannel?.setMethodCallHandler(null)
        }

        override fun detach() {
            val view = flutterView ?: return
            flutterView = null
            view.removeOnFirstFrameRenderedListener(uiListener)
            view.detachFromFlutterEngine()
        }
    }
}
