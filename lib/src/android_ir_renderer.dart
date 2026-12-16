import 'dart:io';

import 'package:flutter_custom_native_splash/src/asset_copier.dart';
import 'package:flutter_custom_native_splash/src/config.dart';
import 'package:flutter_custom_native_splash/src/splash_ir.dart';
import 'package:path/path.dart' as p;

/// Renders a [SplashScreenIr] tree into Android XML layouts, shape drawables,
/// and `SplashActivity.kt`.
abstract final class AndroidIrRenderer {
  /// Keeps splash resources that are only looked up by name at runtime, so
  /// release resource shrinking does not remove them.
  static const _keepXml = '''
<?xml version="1.0" encoding="utf-8"?>
<resources xmlns:tools="http://schemas.android.com/tools"
    tools:keep="@drawable/splash_*,@array/splash_*,@id/splash_*,@string/splash_*,@dimen/splash_*" />
''';

  static List<String> writeFiles({
    required String mainDirPath,
    required String kotlinDirPath,
    required String packageName,
    required String targetActivity,
    required SplashConfig config,
    required SplashScreenIr ir,
    required AssetMapping assets,
    SplashScreenIr? darkIr,
    bool writeKotlin = true,
  }) {
    final written = <String>[];
    final drawableDir = p.join(mainDirPath, 'res/drawable');
    Directory(drawableDir).createSync(recursive: true);

    final ctx = _AndroidXmlContext(
      assets: assets,
      drawableDir: drawableDir,
      written: written,
      scales: ir.scales,
    );
    final xmlBody = ctx.renderNode(ir.root);

    final progressBar = _findProgressBar(ir.root);
    final trackHex = (progressBar?.trackColor ??
            SplashColor.fromHex(config.progressTrackColorHex))
        .toHexArgb();
    final fillHex = (progressBar?.fillColor ??
            SplashColor.fromHex(config.progressFillColorHex))
        .toHexArgb();
    final radiusDp = progressBar?.borderRadius.round() ?? 100;

    final progressXml = File(p.join(drawableDir, 'splash_progress.xml'))
      ..writeAsStringSync('''
<?xml version="1.0" encoding="utf-8"?>
<layer-list xmlns:android="http://schemas.android.com/apk/res/android">
    <item android:id="@android:id/background">
        <shape android:shape="rectangle">
            <corners android:radius="${radiusDp}dp"/>
            <solid android:color="$trackHex"/>
        </shape>
    </item>
    <item android:id="@android:id/progress">
        <clip>
            <shape android:shape="rectangle">
                <corners android:radius="${radiusDp}dp"/>
                <solid android:color="$fillHex"/>
            </shape>
        </clip>
    </item>
</layer-list>
''');
    written.add(progressXml.path);

    final layoutFile =
        File(p.join(mainDirPath, 'res/layout/activity_splash.xml'))
          ..parent.createSync(recursive: true)
          ..writeAsStringSync('''
<?xml version="1.0" encoding="utf-8"?>
<FrameLayout xmlns:android="http://schemas.android.com/apk/res/android"
    android:id="@+id/splash_root"
    android:layout_width="match_parent"
    android:layout_height="match_parent"
    android:background="${ir.backgroundColor.toHexArgb()}">
$xmlBody
</FrameLayout>
''');
    written.add(layoutFile.path);

    final posItems =
        ctx.posRules.map((r) => '        <item>$r</item>').join('\n');
    final safeItems =
        ctx.safeIds.map((id) => '        <item>$id</item>').join('\n');
    if (writeKotlin) {
      written.add(
        (File(p.join(mainDirPath, 'res/raw/splash_keep.xml'))
              ..parent.createSync(recursive: true)
              ..writeAsStringSync(_keepXml))
            .path,
      );
      final pkgSlash = packageName.replaceAll('.', '/');
      written.add(
        (File(p.join(mainDirPath, 'baseline-prof.txt'))
              ..parent.createSync(recursive: true)
              ..writeAsStringSync('''
HSPL$pkgSlash/SplashComponentFactory;->**(**)**
HSPL$pkgSlash/SplashApplication;->**(**)**
L$pkgSlash/SplashComponentFactory;
L$pkgSlash/SplashApplication;
HSPL$pkgSlash/SplashActivity;->**(**)**
HSPL$pkgSlash/SplashActivity\$applyPositionedMetrics\$**;->**(**)**
HSPL$pkgSlash/SplashActivity\$onCreate\$**;->**(**)**
L$pkgSlash/SplashActivity;
L$pkgSlash/SplashActivity\$SplashWarmCheck;
HSPL$pkgSlash/SplashPrewarm;->**(**)**
HSPL$pkgSlash/SplashPrewarm\$Companion;->**(**)**
HSPL$pkgSlash/SplashViews;->**(**)**
L$pkgSlash/SplashPrewarm;
L$pkgSlash/SplashPrewarm\$Companion;
L$pkgSlash/SplashViews;
'''))
            .path,
      );
    }
    final blurItems =
        ctx.blurItems.map((id) => '        <item>$id</item>').join('\n');
    final screenUtilArray = ir.screenUtil != null && ir.scales.isNotEmpty
        ? '    <string-array name="splash_screenutil">\n'
            '        <item>${ir.screenUtil!.designWidth}</item>\n'
            '        <item>${ir.screenUtil!.designHeight}</item>\n'
            '    </string-array>\n'
        : '';
    final metricsFile =
        File(p.join(mainDirPath, 'res/values/splash_metrics.xml'))
          ..parent.createSync(recursive: true)
          ..writeAsStringSync('''
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <string-array name="splash_pos_rules">
$posItems
    </string-array>
    <string-array name="splash_safe_ids">
$safeItems
    </string-array>
    <string-array name="splash_blur_images">
$blurItems
    </string-array>
$screenUtilArray</resources>
''');
    written.add(metricsFile.path);

    if (darkIr != null) {
      final nightDrawableDir = p.join(mainDirPath, 'res/drawable-night');
      Directory(nightDrawableDir).createSync(recursive: true);
      final nightCtx = _AndroidXmlContext(
        assets: assets,
        drawableDir: nightDrawableDir,
        written: written,
        scales: darkIr.scales,
      );
      final nightXmlBody = nightCtx.renderNode(darkIr.root);
      final nightLayoutFile =
          File(p.join(mainDirPath, 'res/layout-night/activity_splash.xml'))
            ..parent.createSync(recursive: true)
            ..writeAsStringSync('''
<?xml version="1.0" encoding="utf-8"?>
<FrameLayout xmlns:android="http://schemas.android.com/apk/res/android"
    android:layout_width="match_parent"
    android:layout_height="match_parent"
    android:background="${darkIr.backgroundColor.toHexArgb()}">
$nightXmlBody
</FrameLayout>
''');
      written.add(nightLayoutFile.path);
    }

    if (!writeKotlin) return written;

    final engineId = targetActivity.endsWith('.AudioServiceActivity')
        ? 'audio_service_engine'
        : 'splash_engine';
    written.add(
      (File(p.join(kotlinDirPath, 'SplashPrewarm.kt'))
            ..writeAsStringSync(
              _splashPrewarmKt(
                packageName,
                gpuPrewarm: config.androidGpuPrewarm,
              ),
            ))
          .path,
    );
    final appFile = File(p.join(kotlinDirPath, 'SplashApplication.kt'));
    final factoryFile =
        File(p.join(kotlinDirPath, 'SplashComponentFactory.kt'));
    if (config.androidPrewarm && config.androidComponentFactory) {
      written.add(
        (appFile..writeAsStringSync(_splashApplicationKt(packageName))).path,
      );
      written.add(
        (factoryFile
              ..writeAsStringSync(_splashComponentFactoryKt(packageName)))
            .path,
      );
    } else {
      if (appFile.existsSync()) appFile.deleteSync();
      if (factoryFile.existsSync()) factoryFile.deleteSync();
    }
    final splashKt = File(p.join(kotlinDirPath, 'SplashActivity.kt'))
      ..writeAsStringSync('''
package $packageName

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
        const val ENGINE_ID = "$engineId"
        const val TARGET_ACTIVITY = "$targetActivity"
        const val CHANNEL = "${config.channelName}"
        const val MIN_SPLASH_DURATION_MS = ${config.minDurationMs}L
        const val MAX_TIMEOUT_MS = ${config.maxTimeoutMs}L
        const val REVEAL_MS = 150L
        const val NATIVE_PROGRESS_MAX = ${config.nativeProgressMax}
        const val DEBUG_HOLD = ${config.debugHold == 'off' ? 'false' : 'true'}
        const val BLUR_FADE_MS = ${config.imageOptimizer.blurFadeMs}L
        const val CONTENT_POLL_MS = 50L
        const val CONTENT_MAX_WAIT_MS = 11000L
        const val PREWARM_ENABLED = ${config.androidPrewarm}
        const val DEFER_APP_STARTUP = ${config.androidDeferStartup}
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
        // alpha-blending the Launcher layer underneath.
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
        val prewarmed = if (PREWARM_ENABLED) SplashPrewarm.take(this) else null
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

        progressBar = ${xmlBody.contains('splash_progress_bar') ? 'findViewById(R.id.splash_progress_bar)' : 'null'}
        percentText = ${xmlBody.contains('splash_percent_text') ? 'findViewById(R.id.splash_percent_text)' : 'null'}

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
            percentText?.text = "\$frozen%"
            applyFrostedBlurBackdrops()
            content.post { loadFullImages() }
            return
        }

        // Start Flutter, deferred Jetpack initializers, and progress ticker only
        // after Frame 1 is scheduled/drawn, keeping main thread free for Frame 1.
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
                percentText?.text = "\$pct%"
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
        percentText?.text = "\$NATIVE_PROGRESS_MAX%"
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
''');
    written.add(splashKt.path);

    return written;
  }

  static String _splashApplicationKt(String packageName) =>
      'package $packageName\n\n'
      '''
import android.app.Application
import android.content.Context
import android.os.Process

class SplashApplication : Application() {
    override fun attachBaseContext(base: Context) {
        try {
            Process.setThreadPriority(Process.THREAD_PRIORITY_URGENT_DISPLAY)
        } catch (_: Throwable) {
        }
        super.attachBaseContext(base)
        SplashPrewarm.provideContext(this)
    }
}
''';

  static String _splashComponentFactoryKt(String packageName) =>
      'package $packageName\n\n'
      '''
import android.app.Application
import android.os.Build
import android.os.Process
import androidx.annotation.RequiresApi
import androidx.core.app.CoreComponentFactory

/**
 * Runs at the very start of bindApplication on API 28+ so pthread/classloading
 * overlap with bindApplication instead of racing SplashActivity.onCreate.
 */
@RequiresApi(Build.VERSION_CODES.P)
class SplashComponentFactory : CoreComponentFactory() {
    override fun instantiateApplication(cl: ClassLoader, className: String): Application {
        try {
            Process.setThreadPriority(Process.THREAD_PRIORITY_URGENT_DISPLAY)
        } catch (_: Throwable) {
        }
        SplashPrewarm.startEarly(cl)
        return super.instantiateApplication(cl, className)
    }
}
''';

  static String _splashPrewarmKt(
    String packageName, {
    bool gpuPrewarm = true,
  }) =>
      'package $packageName\n\n'
      '''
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
 * Cold-start pre-warm. Runs during bindApplication (via SplashComponentFactory /
 * SplashApplication or ContentProvider fallback) to inflate, apply scale tags,
 * pre-apply WindowInsets, and measure/layout the splash tree off the main thread.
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
        private const val GPU_PREWARM = $gpuPrewarm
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

        fun startEarly(cl: ClassLoader) {
            if (!started.compareAndSet(false, true)) return
            Thread({
                try {
                    Process.setThreadPriority(Process.THREAD_PRIORITY_URGENT_DISPLAY)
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
            if (GPU_PREWARM) prewarmGpu(app)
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
                    canvas.drawText("0123456789%", 2f, 58f, paint)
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
''';

  static ProgressBarNode? _findProgressBar(SplashNode node) {
    if (node is ProgressBarNode) return node;
    switch (node) {
      case StackNode(:final children):
      case ColumnNode(:final children):
      case RowNode(:final children):
        for (final c in children) {
          final found = _findProgressBar(c);
          if (found != null) return found;
        }
      case PositionedNode(:final child):
        return _findProgressBar(child);
      case CenterNode(:final child):
      case AlignNode(:final child):
      case PaddingNode(:final child):
      case ExpandedNode(:final child):
      case SafeAreaNode(:final child):
      case DecoratedBoxNode(:final child):
      case ClipRRectNode(:final child):
      case BlurNode(:final child):
      case SizedBoxNode(:final child):
        if (child != null) return _findProgressBar(child);
      case TextNode():
      case ImageAssetNode():
      case SvgAssetNode():
      case ProgressBarNode():
      case PercentTextNode():
        break;
    }
    return null;
  }
}

class _AndroidXmlContext {
  _AndroidXmlContext({
    required this.assets,
    required this.drawableDir,
    required this.written,
    this.scales = const {},
  });

  final Map<SplashNode, Map<String, String>> scales;

  String _tagAttr(
    SplashNode node,
    Map<String, num?> bases,
    String pad, {
    List<String> extra = const [],
  }) {
    final kinds = scales[node] ?? const <String, String>{};
    final entries = <String>[];
    for (final e in kinds.entries) {
      final base = bases[e.key];
      if (base == null) continue;
      entries.add('${e.key}:${e.value}:$base');
    }
    if (bases['lm'] != null) {
      entries.add('lm:-:${bases['lm']}');
    }
    entries.addAll(extra);
    if (entries.isEmpty) return '';
    return '\n$pad    android:tag="sc|${entries.join(';')}"';
  }

  final AssetMapping assets;
  final String drawableDir;
  final List<String> written;
  final List<String> posRules = [];
  final List<String> safeIds = [];
  final List<String> blurItems = [];
  int _imgCounter = 0;
  int _bgCounter = 0;
  int _posCounter = 0;
  String _dp(num v) =>
    v == v.roundToDouble() ? v.round().toString() : v.toStringAsFixed(2);

int _blurCounter = 0;

  String renderNode(
    SplashNode node, {
    int indent = 1,
    String? parentAxis,
  }) {
    final pad = '    ' * indent;
    switch (node) {
      case SafeAreaNode(:final child):
        if (child == null) return '';
        final idName = 'splash_safe_${_posCounter++}';
        safeIds.add(idName);
        final h = parentAxis == 'vertical' ? 'wrap_content' : 'match_parent';
        return '''
$pad<FrameLayout
$pad    android:id="@+id/$idName"
$pad    android:layout_width="match_parent"
$pad    android:layout_height="$h">
${renderNode(child, indent: indent + 1)}
$pad</FrameLayout>''';
      case CenterNode(:final child):
      case AlignNode(:final child):
      case ClipRRectNode(:final child):
        if (child == null) return '';
        return renderNode(child, indent: indent, parentAxis: parentAxis);
      case BlurNode(:final child, :final sigmaX):
        if (child == null) return '';
        final idName = 'splash_blur_${_blurCounter++}';
        return '''
$pad<FrameLayout
$pad    android:id="@+id/$idName"
$pad    android:tag="${(sigmaX * 0.73).toStringAsFixed(2)}"
$pad    android:layout_width="match_parent"
$pad    android:layout_height="wrap_content">
${renderNode(child, indent: indent + 1)}
$pad</FrameLayout>''';
      case ExpandedNode(:final flex, :final child):
        if (parentAxis == 'vertical') {
          if (child == null) {
            return '''
$pad<Space
$pad    android:layout_width="match_parent"
$pad    android:layout_height="0dp"
$pad    android:layout_weight="$flex"/>''';
          }
          final gravity =
              child is CenterNode ? 'center' : 'top|center_horizontal';
          return '''
$pad<LinearLayout
$pad    android:layout_width="match_parent"
$pad    android:layout_height="0dp"
$pad    android:layout_weight="$flex"
$pad    android:gravity="$gravity"
$pad    android:orientation="vertical">
${renderNode(child, indent: indent + 1)}
$pad</LinearLayout>''';
        }
        if (parentAxis == 'horizontal') {
          if (child == null) {
            return '''
$pad<Space
$pad    android:layout_width="0dp"
$pad    android:layout_height="match_parent"
$pad    android:layout_weight="$flex"/>''';
          }
          return '''
$pad<LinearLayout
$pad    android:layout_width="0dp"
$pad    android:layout_height="wrap_content"
$pad    android:layout_weight="$flex"
$pad    android:gravity="center_vertical"
$pad    android:orientation="vertical">
${renderNode(child, indent: indent + 1)}
$pad</LinearLayout>''';
        }
        if (child == null) return '';
        return renderNode(child, indent: indent);
      case PaddingNode(:final padding, :final child):
        if (child == null) return '';
        final padTag = _tagAttr(
            node,
            {
              'pl': padding.left,
              'pt': padding.top,
              'pr': padding.right,
              'pb': padding.bottom,
            },
            pad,);
        final padH = _fillsHeight(child) ? 'match_parent' : 'wrap_content';
        return '''
$pad<FrameLayout$padTag
$pad    android:layout_width="match_parent"
$pad    android:layout_height="$padH"
$pad    android:paddingLeft="${_dp(padding.left)}dp"
$pad    android:paddingTop="${_dp(padding.top)}dp"
$pad    android:paddingRight="${_dp(padding.right)}dp"
$pad    android:paddingBottom="${_dp(padding.bottom)}dp">
${renderNode(child, indent: indent + 1)}
$pad</FrameLayout>''';
      case StackNode(:final children):
        final inner =
            children.map((c) => renderNode(c, indent: indent + 1)).join('\n');
        return '''
$pad<FrameLayout
$pad    android:layout_width="match_parent"
$pad    android:layout_height="match_parent">
$inner
$pad</FrameLayout>''';
      case PositionedNode(
          :final child,
          :final bottom,
          :final top,
          :final left,
          :final right,
          :final topRelativeToHeight,
          :final topOffset,
          :final usesSafeTop,
          :final usesSafeBottom,
        ):
        final idName = 'splash_pos_${_posCounter++}';
        final gravity = bottom != null
            ? 'bottom|center_horizontal'
            : 'top|center_horizontal';
        if (topRelativeToHeight != null || usesSafeTop || usesSafeBottom) {
          final topDp = (top ?? 0).round();
          final bottomDp = (bottom ?? 0).round();
          final mode = topRelativeToHeight != null
              ? 'rel|$topRelativeToHeight|$topOffset'
              : (usesSafeTop ? 'top|$topDp|0' : 'none|0|0');
          final safeB = usesSafeBottom ? '1|$bottomDp' : '0|0';
          final kinds = scales[node] ?? const <String, String>{};
          final kindA =
              (topRelativeToHeight != null ? kinds['to'] : kinds['mt']) ?? '-';
          final kindB = kinds['mb'] ?? '-';
          posRules.add('$idName|$mode|$safeB|$kindA|$kindB');
        }
        final hasRule =
            topRelativeToHeight != null || usesSafeTop || usesSafeBottom;
        final posTag = _tagAttr(
            node,
            {
              'ml': left,
              'mr': right,
              if (!hasRule) 'mt': top,
              if (!hasRule) 'mb': bottom,
            },
            pad,);
        return '''
$pad<FrameLayout
$pad    android:id="@+id/$idName"$posTag
$pad    android:layout_width="match_parent"
$pad    android:layout_height="wrap_content"
$pad    android:layout_gravity="$gravity"
$pad    android:layout_marginTop="${_dp(top ?? 0)}dp"
$pad    android:layout_marginBottom="${_dp(bottom ?? 0)}dp"
$pad    android:layout_marginLeft="${_dp(left ?? 0)}dp"
$pad    android:layout_marginRight="${_dp(right ?? 0)}dp">
${renderNode(child, indent: indent + 1)}
$pad</FrameLayout>''';
      case ColumnNode(:final children):
        final hasExpanded = children.any((c) => c is ExpandedNode);
        final h = hasExpanded ? 'match_parent' : 'wrap_content';
        final inner = children
            .map(
              (c) => renderNode(
                c,
                indent: indent + 1,
                parentAxis: 'vertical',
              ),
            )
            .join('\n');
        return '''
$pad<LinearLayout
$pad    android:layout_width="match_parent"
$pad    android:layout_height="$h"
$pad    android:layout_gravity="center"
$pad    android:gravity="center_horizontal"
$pad    android:orientation="vertical">
$inner
$pad</LinearLayout>''';
      case RowNode(:final children):
        final inner = children
            .map(
              (c) => renderNode(
                c,
                indent: indent + 1,
                parentAxis: 'horizontal',
              ),
            )
            .join('\n');
        return '''
$pad<LinearLayout
$pad    android:layout_width="match_parent"
$pad    android:layout_height="wrap_content"
$pad    android:gravity="center_vertical"
$pad    android:orientation="horizontal">
$inner
$pad</LinearLayout>''';
      case DecoratedBoxNode(
          :final color,
          :final borderRadius,
          :final borderColor,
          :final borderWidth,
          :final child,
        ):
        final bgAttr = _writeShapeDrawable(
          color,
          borderRadius,
          borderColor: borderColor,
          borderWidth: borderWidth,
        );
        final inner =
            child != null ? renderNode(child, indent: indent + 1) : '';
        final h = _fillsHeight(child) ? 'match_parent' : 'wrap_content';
        final boxTag = _tagAttr(node, {'cr': borderRadius}, pad);
        return '''
$pad<FrameLayout$boxTag
$pad    android:layout_width="match_parent"
$pad    android:layout_height="$h"
$pad    android:layout_gravity="center"
$pad    $bgAttr>
$inner
$pad</FrameLayout>''';
      case SizedBoxNode(:final width, :final height, :final child):
        if (child == null) {
          final spaceTag = _tagAttr(node, {'w': width, 'h': height}, pad);
          return '''
$pad<Space$spaceTag
$pad    android:layout_width="${_dp(width ?? 0)}dp"
$pad    android:layout_height="${_dp(height ?? 0)}dp"/>''';
        }
        return renderNode(child, indent: indent);
      case ImageAssetNode(
          :final assetPath,
          :final width,
          :final height,
          :final fit,
        ):
        final res = assets.androidDrawables[assetPath] ?? '@mipmap/ic_launcher';
        final w = width != null ? '${_dp(width)}dp' : 'match_parent';
        final h = height != null ? '${_dp(height)}dp' : 'match_parent';
        final scale = fit == 'cover' ? 'centerCrop' : 'fitCenter';
        final blur = assets.androidBlurDrawables[assetPath];
        var idAttr = '';
        var src = res;
        if (blur != null) {
          final idName = 'splash_img_${_imgCounter++}';
          blurItems.add('$idName|${res.replaceFirst('@drawable/', '')}');
          idAttr = '\n$pad    android:id="@+id/$idName"';
          src = blur;
        }
        final imgTag = _tagAttr(node, {'w': width, 'h': height}, pad);
        return '''
$pad<ImageView$idAttr$imgTag
$pad    android:layout_width="$w"
$pad    android:layout_height="$h"
$pad    android:scaleType="$scale"
$pad    android:src="$src"/>''';
      case SvgAssetNode(:final assetPath, :final width, :final height):
        final res = assets.androidDrawables[assetPath] ?? '@mipmap/ic_launcher';
        final svgTag = _tagAttr(node, {'w': width, 'h': height}, pad);
        return '''
$pad<ImageView$svgTag
$pad    android:layout_width="${_dp(width ?? 24)}dp"
$pad    android:layout_height="${_dp(height ?? 24)}dp"
$pad    android:src="$res"/>''';
      case TextNode(:final text, :final style, :final textAlign):
        final escaped = text
            .replaceAll('&', '&amp;')
            .replaceAll('<', '&lt;')
            .replaceAll('>', '&gt;')
            .replaceAll('"', '&quot;');
        final grav = textAlign.contains('center') ? 'center' : 'start';
        final lineHeightPx = style.height != null && style.height! > 0
            ? (style.fontSize * style.height!).toStringAsFixed(1)
            : null;
        final lineHeightAttr = lineHeightPx == null
            ? ''
            : '\n$pad    android:lineHeight="${lineHeightPx}sp"';
        final fontRes =
            assets.androidFonts['${style.fontFamily}|${style.fontWeight}'];
        final styleAttr = fontRes != null
            ? '\n$pad    android:fontFamily="$fontRes"'
            : style.fontWeight >= 600
                ? '\n$pad    android:textStyle="bold"'
                : style.fontWeight >= 500
                    ? '\n$pad    android:fontFamily="sans-serif-medium"'
                    : '';
        final textTag = _tagAttr(
            node,
            {
              'fs': style.fontSize,
              if (style.height != null && style.height! > 0) 'lm': style.height,
            },
            pad,
            extra: [
              if (style.letterSpacing != null && style.letterSpacing != 0)
                'ls:-:${style.letterSpacing}',
            ],);
        final layoutGrav =
            grav == 'center' ? '\n$pad    android:layout_gravity="center"' : '';
        return '''
$pad<TextView$textTag
$pad    android:layout_width="wrap_content"
$pad    android:layout_height="wrap_content"$layoutGrav
$pad    android:gravity="$grav"
$pad    android:text="$escaped"
$pad    android:textColor="${style.color.toHexArgb()}"
$pad    android:includeFontPadding="false"
$pad    android:textSize="${style.fontSize.round()}sp"$lineHeightAttr$styleAttr/>''';
      case ProgressBarNode(:final height, :final isSlider):
        final barTag = _tagAttr(
          node,
          {'h': height},
          pad,
          extra: [if (isSlider) 'slider:-:1'],
        );
        return '''
$pad<ProgressBar$barTag
$pad    android:id="@+id/splash_progress_bar"
$pad    style="?android:attr/progressBarStyleHorizontal"
$pad    android:layout_width="match_parent"
$pad    android:layout_height="${_dp(height)}dp"
$pad    android:max="10000"
$pad    android:progress="0"
$pad    android:progressDrawable="@drawable/splash_progress"/>''';
      case PercentTextNode(:final color, :final fontSize):
        final pctTag = _tagAttr(node, {'fs': fontSize}, pad);
        return '''
$pad<TextView$pctTag
$pad    android:id="@+id/splash_percent_text"
$pad    android:layout_width="wrap_content"
$pad    android:layout_height="wrap_content"
$pad    android:text="0%"
$pad    android:textColor="${color.toHexArgb()}"
$pad    android:includeFontPadding="false"
$pad    android:textSize="${fontSize.round()}sp"/>''';
    }
  }

  bool _fillsHeight(SplashNode? n) => switch (n) {
        StackNode() || ExpandedNode() => true,
        ColumnNode(:final mainAxisSizeMin) => !mainAxisSizeMin,
        PaddingNode(:final child) ||
        DecoratedBoxNode(:final child) ||
        CenterNode(:final child) ||
        AlignNode(:final child) ||
        ClipRRectNode(:final child) ||
        BlurNode(:final child) =>
          _fillsHeight(child),
        _ => false,
      };

  String _writeShapeDrawable(
    SplashColor? color,
    double borderRadius, {
    SplashColor? borderColor,
    double borderWidth = 0,
  }) {
    final name = 'splash_card_bg_${_bgCounter++}';
    final hex = (color ?? const SplashColor(0x00000000)).toHexArgb();
    final stroke = borderColor != null && borderWidth > 0
        ? '\n    <stroke android:width="${_dp(borderWidth)}dp" '
            'android:color="${borderColor.toHexArgb()}"/>'
        : '';
    final file = File(p.join(drawableDir, '$name.xml'))..writeAsStringSync('''
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android"
    android:shape="rectangle">
    <corners android:radius="${borderRadius.round()}dp"/>
    <solid android:color="$hex"/>$stroke
</shape>
''');
    written.add(file.path);
    return 'android:background="@drawable/$name"';
  }
}
