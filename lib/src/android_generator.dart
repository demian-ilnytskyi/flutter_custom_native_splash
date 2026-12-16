import 'dart:io';

import 'package:flutter_custom_native_splash/src/android_ir_renderer.dart';
import 'package:flutter_custom_native_splash/src/asset_copier.dart';
import 'package:flutter_custom_native_splash/src/config.dart';
import 'package:flutter_custom_native_splash/src/splash_ir.dart';
import 'package:image/image.dart' as img;

/// Generates Android native splash files (`SplashActivity.kt`,
/// `MainActivity.kt`, XML progress drawable & layout, `AndroidManifest.xml`).
abstract final class AndroidSplashGenerator {
  static List<String> generate({
    required String projectRoot,
    required SplashConfig config,
  }) {
    final mainDir = Directory('$projectRoot/android/app/src/main');
    if (!mainDir.existsSync()) {
      throw StateError('Android main directory not found at ${mainDir.path}');
    }

    final packageName =
        config.androidPackageName ?? detectPackageName(projectRoot);
    final packagePath = packageName.replaceAll('.', '/');
    final written = <String>[];

    final progressDrawableFile =
        File('${mainDir.path}/res/drawable/splash_progress.xml')
          ..parent.createSync(recursive: true)
          ..writeAsStringSync(buildProgressDrawable(config));
    written.add(progressDrawableFile.path);

    final themeFile = File('${mainDir.path}/res/values/splash_theme.xml')
      ..parent.createSync(recursive: true)
      ..writeAsStringSync(buildSplashThemeXml(config));
    written.add(themeFile.path);

    final layoutFile = File('${mainDir.path}/res/layout/activity_splash.xml')
      ..parent.createSync(recursive: true)
      ..writeAsStringSync(
        buildActivitySplashXml(
          config,
          splashIcon:
              config.androidSplashIcon ?? detectSplashIcon(mainDir.path),
        ),
      );
    written.add(layoutFile.path);

    final kotlinDir = Directory('${mainDir.path}/kotlin/$packagePath')
      ..createSync(recursive: true);

    final splashActivityFile = File('${kotlinDir.path}/SplashActivity.kt')
      ..writeAsStringSync(
        buildSplashActivityKt(packageName: packageName, config: config),
      );
    written.add(splashActivityFile.path);

    final mainActivityFile = File('${kotlinDir.path}/MainActivity.kt')
      ..writeAsStringSync(buildMainActivityKt(packageName: packageName));
    written.add(mainActivityFile.path);

    final manifestFile = File('${mainDir.path}/AndroidManifest.xml');
    if (manifestFile.existsSync()) {
      manifestFile.writeAsStringSync(
        updateAndroidManifest(
          manifestFile.readAsStringSync(),
          packageName: packageName,
        ),
      );
      written.add(manifestFile.path);
    }

    return written;
  }

  static String detectPackageName(String projectRoot) {
    for (final fileName in ['build.gradle.kts', 'build.gradle']) {
      final gradle = File('$projectRoot/android/app/$fileName');
      if (!gradle.existsSync()) continue;
      final content = gradle.readAsStringSync();
      final nsMatch = RegExp(
        r'''namespace\s*=?\s*["']([^"']+)["']''',
      ).firstMatch(content);
      if (nsMatch != null) return nsMatch.group(1)!;
      final appIdMatch = RegExp(
        r'''applicationId\s*=?\s*["']([^"']+)["']''',
      ).firstMatch(content);
      if (appIdMatch != null) return appIdMatch.group(1)!;
    }

    final kotlinRoot = Directory('$projectRoot/android/app/src/main/kotlin');
    if (kotlinRoot.existsSync()) {
      for (final entity in kotlinRoot.listSync(recursive: true)) {
        if (entity is File && entity.path.endsWith('MainActivity.kt')) {
          final pkgMatch = RegExp(
            r'^\s*package\s+([a-zA-Z0-9_.]+)',
            multiLine: true,
          ).firstMatch(entity.readAsStringSync());
          if (pkgMatch != null) return pkgMatch.group(1)!;
        }
      }
    }

    throw StateError(
      'Could not detect Android package name; '
      'pass SplashConfig.androidPackageName.',
    );
  }

  static String detectSplashIcon(String mainDirPath) {
    final resDir = Directory('$mainDirPath/res');
    if (resDir.existsSync()) {
      for (final entity in resDir.listSync(recursive: true)) {
        if (entity is File &&
            entity.path.contains('/drawable') &&
            entity.uri.pathSegments.last.startsWith('splash_icon.')) {
          return '@drawable/splash_icon';
        }
      }
    }
    return '@mipmap/ic_launcher';
  }

  static String buildSplashThemeXml(SplashConfig config) {
    final launch = config.launchBackgroundHex;
    final isTranslucent = launch == null;
    final bg = launch ?? '@null';
    final barBg = launch ?? '@android:color/transparent';
    return '''
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <style name="CustomSplashTheme" parent="@android:style/Theme.Light.NoTitleBar">
        <item name="android:windowBackground">$bg</item>
        <item name="android:windowIsTranslucent">$isTranslucent</item>
        <item name="android:windowContentOverlay">@null</item>
        <item name="android:windowAnimationStyle">@null</item>
        <item name="android:statusBarColor">$barBg</item>
        <item name="android:navigationBarColor">$barBg</item>
        <item name="android:windowLightStatusBar">true</item>
        <item name="android:windowTranslucentStatus">false</item>
        <item name="android:windowDrawsSystemBarBackgrounds">true</item>
    </style>
</resources>
''';
  }

  static const _transparentDrawableXml = '''
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="rectangle">
    <solid android:color="#00000000" />
</shape>
''';

  static String buildSplashThemeV31Xml(SplashConfig config) {
    final launch = config.launchBackgroundHex;
    final isTranslucent = launch == null;
    final bg = launch ?? config.backgroundColorHex;
    final winBg = launch ?? '@null';
    final barBg = launch ?? '@android:color/transparent';
    return '''
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <style name="CustomSplashTheme" parent="@android:style/Theme.Light.NoTitleBar">
        <item name="android:windowBackground">$winBg</item>
        <item name="android:windowIsTranslucent">$isTranslucent</item>
        <item name="android:windowContentOverlay">@null</item>
        <item name="android:windowAnimationStyle">@null</item>
        <item name="android:statusBarColor">$barBg</item>
        <item name="android:navigationBarColor">$barBg</item>
        <item name="android:windowLightStatusBar">true</item>
        <item name="android:windowDrawsSystemBarBackgrounds">true</item>
        <item name="android:windowSplashScreenBackground">$bg</item>
        <item name="android:windowSplashScreenAnimatedIcon">@drawable/${config.launchIconPath == null ? 'splash_transparent' : 'splash_launch_icon'}</item>
        <item name="android:windowSplashScreenIconBackgroundColor">${config.launchIconBackgroundHex ?? bg}</item>${config.launchBrandingPath == null ? '' : '\n        <item name="android:windowSplashScreenBrandingImage">@drawable/splash_launch_branding</item>'}
    </style>
</resources>
''';
  }

  static String? _copyLaunchAsset(
    String? source,
    String projectRoot,
    String resDir,
    String name,
  ) {
    final dir = Directory('$resDir/drawable-nodpi')
      ..createSync(recursive: true);
    for (final f in dir.listSync().whereType<File>()) {
      if (f.uri.pathSegments.last.split('.').first == name) f.deleteSync();
    }
    if (source == null) return null;
    if (source == 'auto') return _writeBlurIcon(resDir, dir, name);
    final src = File(source.startsWith('/') ? source : '$projectRoot/$source');
    if (!src.existsSync()) return null;
    final ext = src.path.split('.').last.toLowerCase();
    return src.copySync('${dir.path}/$name.$ext').path;
  }

  static String? _writeBlurIcon(String resDir, Directory dir, String name) {
    for (final f in dir.listSync().whereType<File>()) {
      final base = f.uri.pathSegments.last;
      if (!base.startsWith('splash_background_') || !base.contains('_blur.')) {
        continue;
      }
      final image = img.decodeImage(f.readAsBytesSync());
      if (image == null) return null;
      final side = image.width < image.height ? image.width : image.height;
      final square = img.copyCrop(
        image,
        x: (image.width - side) ~/ 2,
        y: (image.height - side) ~/ 2,
        width: side,
        height: side,
      );
      final out = File('${dir.path}/$name.png')
        ..writeAsBytesSync(
          img.encodePng(
            img.copyResize(
              square,
              width: 256,
              height: 256,
              interpolation: img.Interpolation.cubic,
            ),
          ),
        );
      return out.path;
    }
    return null;
  }

  static String? _averageBlurColor(String resDir) {
    final nodpi = Directory('$resDir/drawable-nodpi');
    if (!nodpi.existsSync()) return null;
    for (final f in nodpi.listSync().whereType<File>()) {
      final name = f.uri.pathSegments.last;
      if (!name.startsWith('splash_background_') || !name.contains('_blur.')) {
        continue;
      }
      final image = img.decodeImage(f.readAsBytesSync());
      if (image == null) return null;
      var r = 0;
      var g = 0;
      var b = 0;
      var n = 0;
      for (final px in image) {
        r += px.r.toInt();
        g += px.g.toInt();
        b += px.b.toInt();
        n++;
      }
      if (n == 0) return null;
      String hex(int v) => (v ~/ n).toRadixString(16).padLeft(2, '0');
      return '#${hex(r)}${hex(g)}${hex(b)}'.toUpperCase();
    }
    return null;
  }

  static List<String> _writeThemes(
    String resDir,
    SplashConfig requested,
    String projectRoot, {
    String valuesSuffix = '',
  }) {
    var themeConfig = requested;
    if (requested.launchBackgroundHex == 'auto') {
      themeConfig = SplashConfig(
        backgroundColorHex: requested.backgroundColorHex,
        launchBackgroundHex:
            _averageBlurColor(resDir) ?? requested.backgroundColorHex,
        launchIconPath: requested.launchIconPath,
        launchIconBackgroundHex: requested.launchIconBackgroundHex,
        launchBrandingPath: requested.launchBrandingPath,
      );
    }
    final theme = File('$resDir/values$valuesSuffix/splash_theme.xml')
      ..parent.createSync(recursive: true)
      ..writeAsStringSync(buildSplashThemeXml(themeConfig));
    final staleBg = File('$resDir/drawable/splash_window_bg.xml');
    if (staleBg.existsSync()) {
      staleBg.deleteSync();
    }
    final v31 = File('$resDir/values-v31/splash_theme.xml');
    final transparent = File('$resDir/drawable/splash_transparent.xml');
    if (themeConfig.launchBackgroundHex == null) {
      for (final stale in [v31, transparent, staleBg]) {
        if (stale.existsSync()) stale.deleteSync();
      }
      _copyLaunchAsset(null, projectRoot, resDir, 'splash_launch_icon');
      _copyLaunchAsset(null, projectRoot, resDir, 'splash_launch_branding');
      return [theme.path];
    }
    v31
      ..parent.createSync(recursive: true)
      ..writeAsStringSync(buildSplashThemeV31Xml(themeConfig));
    transparent
      ..parent.createSync(recursive: true)
      ..writeAsStringSync(_transparentDrawableXml);
    final icon = _copyLaunchAsset(
      themeConfig.launchIconPath,
      projectRoot,
      resDir,
      'splash_launch_icon',
    );
    final branding = _copyLaunchAsset(
      themeConfig.launchBrandingPath,
      projectRoot,
      resDir,
      'splash_launch_branding',
    );
    return [
      theme.path,
      v31.path,
      transparent.path,
      if (icon != null) icon,
      if (branding != null) branding,
    ];
  }

  static String buildProgressDrawable(SplashConfig config) {
    return '''
<?xml version="1.0" encoding="utf-8"?>
<layer-list xmlns:android="http://schemas.android.com/apk/res/android">
    <item android:id="@android:id/background">
        <shape android:shape="rectangle">
            <corners android:radius="4dp" />
            <solid android:color="${config.progressTrackColorHex}" />
        </shape>
    </item>
    <item android:id="@android:id/progress">
        <clip>
            <shape android:shape="rectangle">
                <corners android:radius="4dp" />
                <solid android:color="${config.progressFillColorHex}" />
            </shape>
        </clip>
    </item>
</layer-list>
''';
  }

  static String buildActivitySplashXml(
    SplashConfig config, {
    String splashIcon = '@drawable/splash_icon',
  }) {
    final percentView = config.showPercentText
        ? '''
        <TextView
            android:id="@+id/splash_percent"
            android:layout_width="wrap_content"
            android:layout_height="wrap_content"
            android:layout_marginBottom="8dp"
            android:text="0%"
            android:textColor="${config.percentTextColorHex}"
            android:textSize="12sp"
            android:fontFeatureSettings="tnum" />
'''
        : '';

    final progressView = config.showProgressBar
        ? '''
        <ProgressBar
            android:id="@+id/splash_progress"
            style="?android:attr/progressBarStyleHorizontal"
            android:layout_width="match_parent"
            android:layout_height="4dp"
            android:indeterminate="false"
            android:indeterminateDrawable="@null"
            android:max="100"
            android:progress="0"
            android:progressDrawable="@drawable/splash_progress" />
'''
        : '';

    final bottomContainer = (config.showPercentText || config.showProgressBar)
        ? '''
    <LinearLayout
        android:layout_width="match_parent"
        android:layout_height="wrap_content"
        android:layout_gravity="bottom"
        android:layout_marginStart="${config.progressHorizontalPadding}dp"
        android:layout_marginEnd="${config.progressHorizontalPadding}dp"
        android:layout_marginBottom="${config.progressBottomMargin}dp"
        android:orientation="vertical"
        android:gravity="center_horizontal">

$percentView$progressView    </LinearLayout>
'''
        : '';

    return '''
<?xml version="1.0" encoding="utf-8"?>
<FrameLayout xmlns:android="http://schemas.android.com/apk/res/android"
    android:layout_width="match_parent"
    android:layout_height="match_parent"
    android:background="${config.backgroundColorHex}">

    <ImageView
        android:layout_width="match_parent"
        android:layout_height="wrap_content"
        android:layout_gravity="center"
        android:scaleType="fitCenter"
        android:adjustViewBounds="true"
        android:src="$splashIcon"
        android:paddingLeft="${config.logoHorizontalPadding}dp"
        android:paddingRight="${config.logoHorizontalPadding}dp" />
$bottomContainer
</FrameLayout>
''';
  }

  static String buildSplashActivityKt({
    required String packageName,
    required SplashConfig config,
  }) {
    final bgInt = _androidColorInt(config.backgroundColorHex);
    return '''
package $packageName

import android.animation.ObjectAnimator
import android.app.Activity
import android.content.Intent
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.view.animation.DecelerateInterpolator
import android.widget.ProgressBar
import android.widget.TextView
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.FlutterEngineCache
import io.flutter.embedding.engine.dart.DartExecutor
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugins.GeneratedPluginRegistrant

class SplashActivity : Activity() {
    companion object {
        const val ENGINE_ID = "main_flutter_engine"
        const val SPLASH_CHANNEL = "${config.channelName}"
        private const val MIN_SPLASH_DURATION_MS = ${config.minDurationMs}L
        private const val MAX_SPLASH_TIMEOUT_MS = ${config.maxTimeoutMs}L
        private const val PROGRESS_ANIM_MS = ${config.progressAnimMs}L
    }

    private var splashChannel: MethodChannel? = null
    private var progressBar: ProgressBar? = null
    private var percentText: TextView? = null
    private var progressAnimator: ObjectAnimator? = null
    private var currentProgress = 0
    private var isNavigatingToMain = false
    private val handler = Handler(Looper.getMainLooper())
    private var startTimeMs: Long = 0L
    private var minDelayRunnable: Runnable? = null
    private var timeoutRunnable: Runnable? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        startTimeMs = System.currentTimeMillis()

        window.statusBarColor = $bgInt
        window.navigationBarColor = $bgInt

        setContentView(R.layout.activity_splash)
        progressBar = findViewById(R.id.splash_progress)
        percentText = findViewById(R.id.splash_percent)
        applyFrostedBlurBackdrops()

        val cache = FlutterEngineCache.getInstance()
        val existingEngine = cache.get(ENGINE_ID)
        if (existingEngine != null && existingEngine.dartExecutor.isExecutingDart) {
            navigateToMain()
            return
        }

        val engine = existingEngine ?: FlutterEngine(applicationContext).also {
            GeneratedPluginRegistrant.registerWith(it)
            cache.put(ENGINE_ID, it)
        }

        splashChannel = MethodChannel(engine.dartExecutor.binaryMessenger, SPLASH_CHANNEL).apply {
            setMethodCallHandler { call, result ->
                when (call.method) {
                    "setProgress" -> {
                        val progress = (call.arguments as? Number)?.toInt() ?: 0
                        updateProgress(progress)
                        result.success(null)
                    }
                    "hideSplash" -> {
                        updateProgress(100)
                        result.success(null)
                        onFlutterReady()
                    }
                    else -> result.notImplemented()
                }
            }
        }

        timeoutRunnable = Runnable { navigateToMain() }.also {
            handler.postDelayed(it, MAX_SPLASH_TIMEOUT_MS)
        }

        if (!engine.dartExecutor.isExecutingDart) {
            updateProgress(10)
            engine.dartExecutor.executeDartEntrypoint(
                DartExecutor.DartEntrypoint.createDefault()
            )
        }
    }

    private fun updateProgress(target: Int) {
        val clamped = target.coerceIn(0, 100)
        val bar = progressBar
        if (clamped <= currentProgress) return
        currentProgress = clamped
        if (bar == null) {
            percentText?.text = "\$clamped%"
            return
        }
        progressAnimator?.cancel()
        progressAnimator = ObjectAnimator.ofInt(bar, "progress", bar.progress, clamped).apply {
            duration = PROGRESS_ANIM_MS
            interpolator = DecelerateInterpolator()
            addUpdateListener { animator ->
                val value = animator.animatedValue as Int
                percentText?.text = "\$value%"
            }
            start()
        }
    }

    private fun onFlutterReady() {
        timeoutRunnable?.let { handler.removeCallbacks(it) }
        timeoutRunnable = null

        val elapsed = System.currentTimeMillis() - startTimeMs
        val remainingMin = MIN_SPLASH_DURATION_MS - elapsed
        val waitMs = maxOf(remainingMin, PROGRESS_ANIM_MS)
        minDelayRunnable = Runnable { navigateToMain() }.also {
            handler.postDelayed(it, waitMs)
        }
    }

    private fun clearCallbacks() {
        progressAnimator?.cancel()
        progressAnimator = null
        minDelayRunnable?.let { handler.removeCallbacks(it) }
        minDelayRunnable = null
        timeoutRunnable?.let { handler.removeCallbacks(it) }
        timeoutRunnable = null
    }

    private fun navigateToMain() {
        if (isNavigatingToMain || isFinishing) return
        isNavigatingToMain = true
        clearCallbacks()
        splashChannel?.setMethodCallHandler(null)
        startActivity(Intent(this, MainActivity::class.java))
        overridePendingTransition(0, 0)
        finish()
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
        val root = findViewById<android.view.ViewGroup>(android.R.id.content).getChildAt(0) ?: return
        root.post {
            val blurId = resources.getIdentifier("splash_blur_0", "id", packageName)
            if (blurId == 0) return@post
            val blurView = findViewById<android.view.ViewGroup>(blurId) ?: return@post
            if (blurView.width <= 0 || blurView.height <= 0) return@post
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
                return@post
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
            for (i in 0 until 2) {
                val next = android.graphics.Bitmap.createScaledBitmap(
                    small, (small.width / 2).coerceAtLeast(1), (small.height / 2).coerceAtLeast(1), true
                )
                if (small !== cropped) small.recycle()
                small = next
            }
            val blurredSmall = gaussianBlur(small, sigmaDp * resources.displayMetrics.density / 4f)
            if (small !== cropped) small.recycle()
            val blurredFull = android.graphics.Bitmap.createScaledBitmap(blurredSmall, eW, eH, true)
            blurredSmall.recycle()
            cropped.recycle()
            val blurred = android.graphics.Bitmap.createBitmap(blurredFull, left - eLeft, top - eTop, cropW, cropH)
            blurredFull.recycle()

            val radiusPx = 38f * resources.displayMetrics.density
            val rounded = android.graphics.Bitmap.createBitmap(
                cropW, cropH, android.graphics.Bitmap.Config.ARGB_8888
            )
            val rc = android.graphics.Canvas(rounded)
            val paint = android.graphics.Paint(android.graphics.Paint.ANTI_ALIAS_FLAG)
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
    }

    override fun onDestroy() {
        clearCallbacks()
        splashChannel?.setMethodCallHandler(null)
        splashChannel = null
        super.onDestroy()
    }
}
''';
  }

  static String buildMainActivityKt({required String packageName}) {
    return '''
package $packageName

import android.content.Context
import android.content.pm.ActivityInfo
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.FlutterEngineCache

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        requestedOrientation = ActivityInfo.SCREEN_ORIENTATION_SENSOR_PORTRAIT
    }

    override fun provideFlutterEngine(context: Context): FlutterEngine? {
        return FlutterEngineCache.getInstance().get(SplashActivity.ENGINE_ID)
    }
}
''';
  }

  static String updateAndroidManifest(
    String manifest, {
    String? packageName,
    bool prewarm = false,
    bool componentFactory = false,
    bool deferStartup = false,
  }) {
    final activityName =
        packageName != null ? '$packageName.SplashActivity' : '.SplashActivity';
    var updated = removeDeferredStartupProvider(removePrewarmProvider(manifest));
    updated = updated.replaceAll(
      'android:theme="@style/LaunchTheme"',
      'android:theme="@style/NormalTheme"',
    );
    updated = updated.replaceAll(
      RegExp(
        r'\s*android:name\s*=\s*["\x27](?:\$\{applicationName\}|io\.flutter\.app\.FlutterApplication)["\x27]',
      ),
      '',
    );

    final appTagMatch = RegExp(r'<application\b[^>]*>').firstMatch(updated);
    var usedComponentFactory = false;
    if (appTagMatch != null) {
      final appTag = appTagMatch.group(0)!;
      final existingName = RegExp(
        r'android:name\s*=\s*["\x27]([^"\x27]+)["\x27]',
      ).firstMatch(appTag)?.group(1);
      final existingFactory = RegExp(
        r'android:appComponentFactory\s*=\s*["\x27]([^"\x27]+)["\x27]',
      ).firstMatch(appTag)?.group(1);

      final canSetAppName = existingName == null ||
          existingName.endsWith('.SplashApplication') ||
          existingName == 'SplashApplication';
      final canSetFactory = existingFactory == null ||
          existingFactory == 'androidx.core.app.CoreComponentFactory' ||
          existingFactory.endsWith('.SplashComponentFactory') ||
          existingFactory == 'SplashComponentFactory';

      if (prewarm && componentFactory && canSetAppName && canSetFactory) {
        final splashApp = packageName != null
            ? '$packageName.SplashApplication'
            : '.SplashApplication';
        final splashFactory = packageName != null
            ? '$packageName.SplashComponentFactory'
            : '.SplashComponentFactory';
        var newAppTag = _stripSplashAppAttrs(appTag);
        newAppTag = newAppTag.replaceFirst(
          '<application',
          '<application\n        android:name="$splashApp"\n        android:appComponentFactory="$splashFactory"\n        tools:replace="android:appComponentFactory"',
        );
        updated = updated.replaceRange(
          appTagMatch.start,
          appTagMatch.end,
          newAppTag,
        );
        updated = _ensureToolsNamespace(updated);
        usedComponentFactory = true;
      } else {
        final cleanedTag = _stripSplashAppAttrs(appTag);
        if (cleanedTag != appTag) {
          updated = updated.replaceRange(
            appTagMatch.start,
            appTagMatch.end,
            cleanedTag,
          );
        }
      }
    }

    if (prewarm && !usedComponentFactory) {
      updated = _addPrewarmProvider(
        updated,
        packageName != null ? '$packageName.SplashPrewarm' : '.SplashPrewarm',
      );
    }
    if (deferStartup) {
      updated = _ensureToolsNamespace(updated);
      updated = _addDeferredStartupProvider(updated);
    }
    updated = updated.replaceAll(
      'android:theme="@android:style/Theme.Light.NoTitleBar"',
      'android:theme="@style/CustomSplashTheme"',
    );
    if (packageName != null) {
      updated = updated.replaceAll(
        'android:name=".SplashActivity"',
        'android:name="$activityName"',
      );
    }
    if (updated.contains(activityName)) {
      return updated;
    }

    final launcherIntentRegex = RegExp(
      r'<intent-filter>\s*<action\s+android:name="android\.intent\.action\.MAIN"\s*/>\s*<category\s+android:name="android\.intent\.category\.LAUNCHER"\s*/>\s*</intent-filter>',
      multiLine: true,
    );

    updated = updated.replaceFirst(launcherIntentRegex, '');

    final splashActivityEntry = '''
        <activity
            android:name="$activityName"
            android:exported="true"
            android:launchMode="singleTop"
            android:taskAffinity=""
            android:theme="@style/CustomSplashTheme"
            android:configChanges="orientation|keyboardHidden|keyboard|screenSize|smallestScreenSize|locale|layoutDirection|fontScale|screenLayout|density|uiMode"
            android:hardwareAccelerated="true"
            android:windowSoftInputMode="adjustResize">
            <intent-filter>
                <action android:name="android.intent.action.MAIN"/>
                <category android:name="android.intent.category.LAUNCHER"/>
            </intent-filter>
        </activity>
''';

    return updated.replaceFirst(
      RegExp(r'<activity\b'),
      '$splashActivityEntry\n        <activity',
    );
  }

  /// Registers the `SplashPrewarm` provider that builds the splash view tree
  /// on a worker thread during `bindApplication` (cold-start pre-warm).
  static String _addPrewarmProvider(String manifest, String providerName) {
    final application = RegExp(r'<application\b[^>]*>').firstMatch(manifest);
    if (application == null) return manifest;
    final entry = '\n        <provider\n'
        '            android:name="$providerName"\n'
        '            android:authorities="\${applicationId}.splash-prewarm"\n'
        '            android:exported="false"\n'
        '            android:initOrder="1000" />';
    return manifest.replaceRange(application.end, application.end, entry);
  }

  /// Removes the `SplashPrewarm` provider added by [updateAndroidManifest].
  static String removePrewarmProvider(String manifest) => manifest.replaceAll(
        RegExp(r'\s*<provider\s[^>]*SplashPrewarm[^>]*/>'),
        '',
      );

  /// Removes the `SplashOverlayInitializer` provider written by the
  /// overlay-based variant of this package.
  static String removeOverlayProvider(String manifest) => manifest.replaceAll(
        RegExp(
          r'\s*<provider\s[^>]*SplashOverlayInitializer[^>]*/>',
        ),
        '',
      );

  static String _ensureToolsNamespace(String manifest) {
    if (manifest.contains('xmlns:tools=')) return manifest;
    return manifest.replaceFirst(
      '<manifest',
      '<manifest\n    xmlns:tools="http://schemas.android.com/tools"',
    );
  }

  static String _stripSplashAppAttrs(String appTag) {
    var out = appTag.replaceAll(
      RegExp(
        r'\s*android:name\s*=\s*["\x27][^"\x27]*\.?SplashApplication["\x27]',
      ),
      '',
    );
    out = out.replaceAll(
      RegExp(
        r'\s*android:appComponentFactory\s*=\s*["\x27][^"\x27]*\.?SplashComponentFactory["\x27]',
      ),
      '',
    );
    out = out.replaceAll(
      RegExp(
        r'\s*tools:replace\s*=\s*["\x27]android:appComponentFactory["\x27]',
      ),
      '',
    );
    return out;
  }

  static String _addDeferredStartupProvider(String manifest) {
    const entry = '\n        <provider\n'
        '            android:name="androidx.startup.InitializationProvider"\n'
        '            android:authorities="\${applicationId}.androidx-startup"\n'
        '            android:enabled="false"\n'
        '            tools:replace="android:enabled" />';
    final idx = manifest.lastIndexOf('</application>');
    if (idx < 0) return manifest;
    return manifest.replaceRange(idx, idx, '$entry\n    ');
  }

  static String removeDeferredStartupProvider(String manifest) =>
      manifest.replaceAll(
        RegExp(
          r'\s*<provider\b[^>]*androidx\.startup\.InitializationProvider[^>]*/>',
          multiLine: true,
        ),
        '',
      );

  static String _androidColorInt(String hex) {
    final cleaned = hex.trim().replaceFirst('#', '').toUpperCase();
    return '0xFF$cleaned.toInt()';
  }

  /// Generates Android native splash files from a [SplashScreenIr] tree.
  static List<String> generateFromIr({
    required String projectRoot,
    required SplashConfig config,
    required SplashScreenIr ir,
    required AssetMapping assets,
    SplashScreenIr? darkIr,
  }) {
    final mainDir = Directory('$projectRoot/android/app/src/main');
    if (!mainDir.existsSync()) {
      throw StateError('Android main directory not found at ${mainDir.path}');
    }

    final packageName =
        config.androidPackageName ?? detectPackageName(projectRoot);
    final packagePath = packageName.replaceAll('.', '/');
    final written = <String>[];

    final themeConfig = SplashConfig(
      backgroundColorHex: ir.backgroundColor.toHexRgb(),
      launchBackgroundHex: config.launchBackgroundHex,
      launchIconPath: config.launchIconPath,
      launchIconBackgroundHex: config.launchIconBackgroundHex,
      launchBrandingPath: config.launchBrandingPath,
    );
    written
        .addAll(_writeThemes('${mainDir.path}/res', themeConfig, projectRoot));
    if (darkIr != null) {
      final darkThemeConfig = SplashConfig(
        backgroundColorHex: darkIr.backgroundColor.toHexRgb(),
        launchBackgroundHex: config.launchBackgroundHex,
        launchIconPath: config.launchIconPath,
        launchIconBackgroundHex: config.launchIconBackgroundHex,
        launchBrandingPath: config.launchBrandingPath,
      );
      written.addAll(
        _writeThemes(
          '${mainDir.path}/res',
          darkThemeConfig,
          projectRoot,
          valuesSuffix: '-night',
        ),
      );
    }

    final kotlinDir = Directory('${mainDir.path}/kotlin/$packagePath')
      ..createSync(recursive: true);
    final manifestFile = File('${mainDir.path}/AndroidManifest.xml');
    final targetActivity = manifestFile.existsSync()
        ? detectLauncherActivity(manifestFile.readAsStringSync(), packageName)
        : '$packageName.MainActivity';

    written.addAll(
      AndroidIrRenderer.writeFiles(
        mainDirPath: mainDir.path,
        kotlinDirPath: kotlinDir.path,
        packageName: packageName,
        targetActivity: targetActivity,
        config: config,
        ir: ir,
        assets: assets,
        darkIr: darkIr,
      ),
    );

    if (targetActivity.endsWith('.MainActivity')) {
      final mainActivityFile = File('${kotlinDir.path}/MainActivity.kt')
        ..writeAsStringSync(buildMainActivityKt(packageName: packageName));
      written.add(mainActivityFile.path);
    }

    final overlayKt = File('${kotlinDir.path}/SplashOverlay.kt');
    if (overlayKt.existsSync()) overlayKt.deleteSync();

    if (manifestFile.existsSync()) {
      manifestFile.writeAsStringSync(
        updateAndroidManifest(
          removeOverlayProvider(manifestFile.readAsStringSync()),
          packageName: packageName,
          prewarm: config.androidPrewarm,
          componentFactory: config.androidComponentFactory,
          deferStartup: config.androidDeferStartup,
        ),
      );
      written.add(manifestFile.path);
    }

    return written;
  }

  /// Generates flavor-specific Android splash resources under
  /// `android/app/src/<androidSourceSet>/res/`.
  static List<String> generateFlavorResources({
    required String projectRoot,
    required String androidSourceSet,
    required SplashConfig config,
    required SplashScreenIr ir,
    required AssetMapping assets,
  }) {
    final flavorDir = '$projectRoot/android/app/src/$androidSourceSet';
    final themeConfig = SplashConfig(
      backgroundColorHex: ir.backgroundColor.toHexRgb(),
      launchBackgroundHex: config.launchBackgroundHex,
      launchIconPath: config.launchIconPath,
      launchIconBackgroundHex: config.launchIconBackgroundHex,
      launchBrandingPath: config.launchBrandingPath,
    );
    final themes = _writeThemes('$flavorDir/res', themeConfig, projectRoot);
    final rendered = AndroidIrRenderer.writeFiles(
      mainDirPath: flavorDir,
      kotlinDirPath: '',
      packageName: '',
      targetActivity: '',
      config: config,
      ir: ir,
      assets: assets,
      writeKotlin: false,
    );
    return [
      ...themes,
      ...rendered,
    ];
  }

  /// Detects the existing launcher activity class from `AndroidManifest.xml`.
  static String detectLauncherActivity(
    String manifestContent,
    String packageName,
  ) {
    final activityPattern = RegExp(
      r'<activity\b([^>]*?)(?:/>|>([\s\S]*?)</activity>)',
    );
    String? firstCandidate;
    for (final m in activityPattern.allMatches(manifestContent)) {
      final attrs = m.group(1) ?? '';
      final nameMatch = RegExp(
        r'''android:name\s*=\s*["']([^"']+)["']''',
      ).firstMatch(attrs);
      if (nameMatch == null) continue;
      final raw = nameMatch.group(1)!;
      if (raw == '.SplashActivity' || raw.endsWith('.SplashActivity')) continue;
      final resolved = raw.startsWith('.') ? '$packageName$raw' : raw;
      firstCandidate ??= resolved;
      final body = m.group(2) ?? '';
      if (body.contains('android.intent.category.LAUNCHER')) {
        return resolved;
      }
    }
    return firstCandidate ?? '$packageName.MainActivity';
  }

  /// Removes generated Android splash files and restores `AndroidManifest.xml`.
  static List<String> remove(String projectRoot) {
    final affected = <String>[];
    final srcDir = Directory('$projectRoot/android/app/src');
    if (!srcDir.existsSync()) return affected;

    for (final flavorDir in srcDir.listSync().whereType<Directory>()) {
      for (final lang in ['kotlin', 'java']) {
        final langDir = Directory('${flavorDir.path}/$lang');
        if (!langDir.existsSync()) continue;
        for (final entity in langDir.listSync(recursive: true)) {
          if (entity is File &&
              (entity.path.endsWith('SplashActivity.kt') ||
                  entity.path.endsWith('SplashPrewarm.kt') ||
                  entity.path.endsWith('SplashApplication.kt') ||
                  entity.path.endsWith('SplashComponentFactory.kt'))) {
            entity.deleteSync();
            affected.add(entity.path);
          } else if (entity is File &&
              entity.path.endsWith('MainActivity.kt')) {
            final before = entity.readAsStringSync();
            final after = _revertMainActivityKt(before);
            if (after != before) {
              entity.writeAsStringSync(after);
              affected.add(entity.path);
            }
          }
        }
      }

      final resDir = Directory('${flavorDir.path}/res');
      if (!resDir.existsSync()) continue;
      for (final resSub in resDir.listSync().whereType<Directory>()) {
        final dirName =
            resSub.uri.pathSegments.where((s) => s.isNotEmpty).lastOrNull;
        if (dirName == null) continue;
        for (final file in resSub.listSync().whereType<File>()) {
          final fileName = file.uri.pathSegments.last;
          final isGenerated = (dirName.startsWith('layout') &&
                  fileName == 'activity_splash.xml') ||
              (dirName == 'raw' && fileName == 'splash_keep.xml') ||
              (dirName.startsWith('values') &&
                  fileName.startsWith('splash_')) ||
              (dirName.startsWith('drawable') &&
                  fileName.startsWith('splash_'));
          if (isGenerated) {
            file.deleteSync();
            affected.add(file.path);
          }
        }
        if (resSub.listSync().isEmpty) {
          resSub.deleteSync();
        }
      }
    }

    final manifestFile = File('${srcDir.path}/main/AndroidManifest.xml');
    if (manifestFile.existsSync()) {
      final before = manifestFile.readAsStringSync();
      final after = revertAndroidManifest(before);
      if (after != before) {
        manifestFile.writeAsStringSync(after);
        affected.add(manifestFile.path);
      }
    }

    return affected;
  }

  /// Reverts `AndroidManifest.xml` changes made by [updateAndroidManifest].
  static String revertAndroidManifest(String manifest) {
    var updated = removeDeferredStartupProvider(
      removePrewarmProvider(removeOverlayProvider(manifest)),
    );
    final appTagMatch = RegExp(r'<application\b[^>]*>').firstMatch(updated);
    if (appTagMatch != null) {
      final appTag = appTagMatch.group(0)!;
      final cleaned = _stripSplashAppAttrs(appTag);
      if (cleaned != appTag) {
        updated = updated.replaceRange(
          appTagMatch.start,
          appTagMatch.end,
          cleaned,
        );
      }
    }

    final splashActivityRegex = RegExp(
      r'\s*<activity\b[^>]*android:name\s*=\s*["\x27][^"\x27]*\.?SplashActivity["\x27][^>]*(?:\/>|>[\s\S]*?<\/activity>)',
      multiLine: true,
    );
    updated = updated.replaceAll(splashActivityRegex, '');

    updated = updated.replaceAll(
      'android:theme="@style/NormalTheme"',
      'android:theme="@style/LaunchTheme"',
    );
    updated = updated.replaceAll(
      'android:theme="@style/CustomSplashTheme"',
      'android:theme="@style/LaunchTheme"',
    );

    if (!updated.contains('android.intent.category.LAUNCHER')) {
      const launcherFilter = '''
            <intent-filter>
                <action android:name="android.intent.action.MAIN"/>
                <category android:name="android.intent.category.LAUNCHER"/>
            </intent-filter>''';
      final firstActivityClose = RegExp(r'<activity\b[^>]*>').firstMatch(
        updated,
      );
      if (firstActivityClose != null) {
        updated = updated.replaceRange(
          firstActivityClose.end,
          firstActivityClose.end,
          '\n$launcherFilter',
        );
      }
    }

    return updated;
  }

  static String _revertMainActivityKt(String source) {
    if (!source.contains('SplashActivity.ENGINE_ID')) return source;
    final pkgMatch =
        RegExp(r'^package\s+([^\s;]+)', multiLine: true).firstMatch(source);
    final packageName = pkgMatch?.group(1);
    if (packageName != null &&
        source.trim() == buildMainActivityKt(packageName: packageName).trim()) {
      return 'package $packageName\n\n'
          'import io.flutter.embedding.android.FlutterActivity\n\n'
          'class MainActivity : FlutterActivity()\n';
    }
    return source
        .replaceAll(
          RegExp(
            r'\n?[ \t]*override fun provideFlutterEngine\([^)]*\): FlutterEngine\?\s*\{[^}]*\}',
            multiLine: true,
          ),
          '',
        )
        .replaceAll('import io.flutter.embedding.engine.FlutterEngine\n', '')
        .replaceAll(
          'import io.flutter.embedding.engine.FlutterEngineCache\n',
          '',
        );
  }
}
