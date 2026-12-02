import 'dart:io';

import 'package:flutter_custom_native_splash/src/asset_copier.dart';
import 'package:flutter_custom_native_splash/src/config.dart';
import 'package:flutter_custom_native_splash/src/splash_ir.dart';
import 'package:path/path.dart' as p;

/// Renders a [SplashScreenIr] tree into Android XML layouts, shape drawables,
/// and `SplashActivity.kt`.
abstract final class AndroidIrRenderer {
  static List<String> writeFiles({
    required String mainDirPath,
    required String kotlinDirPath,
    required String packageName,
    required String targetActivity,
    required SplashConfig config,
    required SplashScreenIr ir,
    required AssetMapping assets,
  }) {
    final resolvedTarget = targetActivity;
    final written = <String>[];
    final drawableDir = p.join(mainDirPath, 'res/drawable');
    Directory(drawableDir).createSync(recursive: true);

    final ctx = _AndroidXmlContext(
      assets: assets,
      drawableDir: drawableDir,
      written: written,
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

    final splashKt = File(p.join(kotlinDirPath, 'SplashActivity.kt'))
      ..writeAsStringSync('''
package $packageName

import android.animation.ObjectAnimator
import android.app.Activity
import android.content.Intent
import android.graphics.Color
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.view.View
import android.view.WindowInsets
import android.view.animation.DecelerateInterpolator
import android.widget.FrameLayout
import android.widget.ProgressBar
import android.widget.TextView
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.FlutterEngineCache
import io.flutter.embedding.engine.dart.DartExecutor
import io.flutter.plugin.common.MethodChannel

class SplashActivity : Activity() {

    private var progressBar: ProgressBar? = null
    private var percentText: TextView? = null
    private val handler = Handler(Looper.getMainLooper())

    private var minDurationElapsed = false
    private var flutterReady = false
    private var hasTransitioned = false

    companion object {
        const val ENGINE_ID = "splash_engine"
        const val TARGET_ACTIVITY = "$resolvedTarget"
        const val CHANNEL = "${config.channelName}"
        const val MIN_SPLASH_DURATION_MS = ${config.minDurationMs}L
        const val MAX_TIMEOUT_MS = ${config.maxTimeoutMs}L
        const val PROGRESS_ANIM_MS = ${config.progressAnimMs}L
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            window.setDecorFitsSystemWindows(false)
        } else {
            @Suppress("DEPRECATION")
            window.decorView.systemUiVisibility = (
                View.SYSTEM_UI_FLAG_LAYOUT_STABLE or
                    View.SYSTEM_UI_FLAG_LAYOUT_FULLSCREEN or
                    View.SYSTEM_UI_FLAG_LAYOUT_HIDE_NAVIGATION
                )
        }
        window.statusBarColor = Color.TRANSPARENT
        window.navigationBarColor = Color.TRANSPARENT

        setContentView(R.layout.activity_splash)
        applyPositionedMetrics()

        progressBar = ${xmlBody.contains('splash_progress_bar') ? 'findViewById(R.id.splash_progress_bar)' : 'null'}
        percentText = ${xmlBody.contains('splash_percent_text') ? 'findViewById(R.id.splash_percent_text)' : 'null'}

        val engine = FlutterEngine(this)
        engine.dartExecutor.executeDartEntrypoint(
            DartExecutor.DartEntrypoint.createDefault()
        )
        FlutterEngineCache.getInstance().put(ENGINE_ID, engine)

        MethodChannel(engine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "setProgress" -> {
                        val value = (call.arguments as? Int) ?: 0
                        runOnUiThread { updateProgress(value) }
                        result.success(null)
                    }
                    "hideSplash" -> {
                        runOnUiThread {
                            flutterReady = true
                            tryTransition()
                        }
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }

        handler.postDelayed({
            minDurationElapsed = true
            tryTransition()
        }, MIN_SPLASH_DURATION_MS)

        handler.postDelayed({
            forceTransition()
        }, MAX_TIMEOUT_MS)
    }

    private fun applyPositionedMetrics() {
        val root = findViewById<View>(R.id.splash_root) ?: return
        val density = resources.displayMetrics.density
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
${ctx.kotlinPositioning}            insets
        }
    }

    private fun updateProgress(percent: Int) {
        val clamped = percent.coerceIn(0, 100)
        percentText?.text = "\$clamped%"
        val bar = progressBar ?: return
        val anim = ObjectAnimator.ofInt(bar, "progress", bar.progress, clamped)
        anim.duration = PROGRESS_ANIM_MS
        anim.interpolator = DecelerateInterpolator()
        anim.start()
    }

    private fun tryTransition() {
        if (minDurationElapsed && flutterReady && !hasTransitioned) {
            transitionToMain()
        }
    }

    private fun forceTransition() {
        if (!hasTransitioned) {
            transitionToMain()
        }
    }

    private fun transitionToMain() {
        hasTransitioned = true
        handler.removeCallbacksAndMessages(null)
        val intent = Intent().setClassName(this, TARGET_ACTIVITY)
        startActivity(intent)
        overridePendingTransition(android.R.anim.fade_in, android.R.anim.fade_out)
        finish()
    }

    override fun onDestroy() {
        handler.removeCallbacksAndMessages(null)
        super.onDestroy()
    }
}
''');
    written.add(splashKt.path);

    return written;
  }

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
  });

  final AssetMapping assets;
  final String drawableDir;
  final List<String> written;
  final StringBuffer kotlinPositioning = StringBuffer();
  int _bgCounter = 0;
  int _posCounter = 0;

  String renderNode(SplashNode node, {int indent = 1, String? parentAxis}) {
    final pad = '    ' * indent;
    switch (node) {
      case SafeAreaNode(:final child):
        if (child == null) return '';
        final idName = 'splash_safe_${_posCounter++}';
        final viewExpr = 'findViewById<View>(R.id.$idName)';
        kotlinPositioning.writeln(
          '            $viewExpr?.setPadding(0, sysTop, 0, sysBottom)',
        );
        return '''
$pad<FrameLayout
$pad    android:id="@+id/$idName"
$pad    android:layout_width="match_parent"
$pad    android:layout_height="match_parent">
${renderNode(child, indent: indent + 1)}
$pad</FrameLayout>''';
      case CenterNode(:final child):
      case AlignNode(:final child):
      case ClipRRectNode(:final child):
      case BlurNode(:final child):
        if (child == null) return '';
        return renderNode(child, indent: indent);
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
        return '''
$pad<FrameLayout
$pad    android:layout_width="match_parent"
$pad    android:layout_height="wrap_content"
$pad    android:paddingLeft="${padding.left.round()}dp"
$pad    android:paddingTop="${padding.top.round()}dp"
$pad    android:paddingRight="${padding.right.round()}dp"
$pad    android:paddingBottom="${padding.bottom.round()}dp">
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
          kotlinPositioning.writeln('''
            findViewById<View>(R.id.$idName)?.let { posView ->
                val lp = posView.layoutParams as FrameLayout.LayoutParams
                ${topRelativeToHeight != null ? 'lp.topMargin = (resources.displayMetrics.heightPixels * $topRelativeToHeight + ($topOffset * density)).toInt()' : (usesSafeTop ? 'lp.topMargin = sysTop + ($topDp * density).toInt()' : '')}
                ${usesSafeBottom ? 'lp.bottomMargin = sysBottom + ($bottomDp * density).toInt()' : ''}
                posView.layoutParams = lp
            }''');
        }
        return '''
$pad<FrameLayout
$pad    android:id="@+id/$idName"
$pad    android:layout_width="match_parent"
$pad    android:layout_height="wrap_content"
$pad    android:layout_gravity="$gravity"
$pad    android:layout_marginTop="${(top ?? 0).round()}dp"
$pad    android:layout_marginBottom="${(bottom ?? 0).round()}dp"
$pad    android:layout_marginLeft="${(left ?? 0).round()}dp"
$pad    android:layout_marginRight="${(right ?? 0).round()}dp">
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
      case DecoratedBoxNode(:final color, :final borderRadius, :final child):
        final bgAttr = _writeShapeDrawable(color, borderRadius);
        final inner =
            child != null ? renderNode(child, indent: indent + 1) : '';
        final h = child is StackNode || child is ExpandedNode
            ? 'match_parent'
            : 'wrap_content';
        return '''
$pad<FrameLayout
$pad    android:layout_width="match_parent"
$pad    android:layout_height="$h"
$pad    android:layout_gravity="center"
$pad    $bgAttr>
$inner
$pad</FrameLayout>''';
      case SizedBoxNode(:final width, :final height, :final child):
        if (child == null) {
          return '''
$pad<Space
$pad    android:layout_width="${width?.round() ?? 0}dp"
$pad    android:layout_height="${height?.round() ?? 0}dp"/>''';
        }
        return renderNode(child, indent: indent);
      case ImageAssetNode(
          :final assetPath,
          :final width,
          :final height,
          :final fit,
        ):
        final res = assets.androidDrawables[assetPath] ?? '@mipmap/ic_launcher';
        final w = width != null ? '${width.round()}dp' : 'match_parent';
        final h = height != null ? '${height.round()}dp' : 'match_parent';
        final scale = fit == 'cover' ? 'centerCrop' : 'fitCenter';
        return '''
$pad<ImageView
$pad    android:layout_width="$w"
$pad    android:layout_height="$h"
$pad    android:scaleType="$scale"
$pad    android:src="$res"/>''';
      case SvgAssetNode(:final assetPath, :final width, :final height):
        final res = assets.androidDrawables[assetPath] ?? '@mipmap/ic_launcher';
        return '''
$pad<ImageView
$pad    android:layout_width="${(width ?? 24).round()}dp"
$pad    android:layout_height="${(height ?? 24).round()}dp"
$pad    android:src="$res"/>''';
      case TextNode(:final text, :final style, :final textAlign):
        final escaped = text
            .replaceAll('&', '&amp;')
            .replaceAll('<', '&lt;')
            .replaceAll('>', '&gt;')
            .replaceAll('"', '&quot;');
        final grav = textAlign.contains('center') ? 'center' : 'start';
        final styleAttr =
            style.fontWeight >= 600 ? '\n$pad    android:textStyle="bold"' : '';
        return '''
$pad<TextView
$pad    android:layout_width="wrap_content"
$pad    android:layout_height="wrap_content"
$pad    android:gravity="$grav"
$pad    android:text="$escaped"
$pad    android:textColor="${style.color.toHexArgb()}"
$pad    android:textSize="${style.fontSize.round()}sp"$styleAttr/>''';
      case ProgressBarNode(:final height):
        return '''
$pad<ProgressBar
$pad    android:id="@+id/splash_progress_bar"
$pad    style="?android:attr/progressBarStyleHorizontal"
$pad    android:layout_width="match_parent"
$pad    android:layout_height="${height.round()}dp"
$pad    android:max="100"
$pad    android:progress="0"
$pad    android:progressDrawable="@drawable/splash_progress"/>''';
      case PercentTextNode(:final color, :final fontSize):
        return '''
$pad<TextView
$pad    android:id="@+id/splash_percent_text"
$pad    android:layout_width="wrap_content"
$pad    android:layout_height="wrap_content"
$pad    android:text="0%"
$pad    android:textColor="${color.toHexArgb()}"
$pad    android:textSize="${fontSize.round()}sp"/>''';
    }
  }

  String _writeShapeDrawable(SplashColor? color, double borderRadius) {
    final name = 'splash_card_bg_${_bgCounter++}';
    final hex = (color ?? const SplashColor(0x00000000)).toHexArgb();
    final file = File(p.join(drawableDir, '$name.xml'))..writeAsStringSync('''
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android"
    android:shape="rectangle">
    <corners android:radius="${borderRadius.round()}dp"/>
    <solid android:color="$hex"/>
</shape>
''');
    written.add(file.path);
    return 'android:background="@drawable/$name"';
  }
}
