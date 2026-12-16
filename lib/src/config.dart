import 'package:flutter_custom_native_splash/src/image_optimizer.dart';

/// Configuration for generating custom native iOS and Android splash screens.
class SplashConfig {
  const SplashConfig({
    this.backgroundColorHex = '#FFFFFF',
    this.progressTrackColorHex = '#E5E7EB',
    this.progressFillColorHex = '#111827',
    this.percentTextColorHex = '#111827',
    this.showProgressBar = true,
    this.showPercentText = true,
    this.minDurationMs = 0,
    this.maxTimeoutMs = 8000,
    this.nativeProgressMax = 100,
    this.debugHold = 'off',
    this.progressAnimMs = 220,
    this.channelName = 'com.example.flutter_custom_native_splash/splash',
    this.androidPackageName,
    this.androidSplashIcon,
    this.iosLaunchImageName = 'LaunchImage',
    this.iosLaunchScreenBackgroundHex,
    this.logoHorizontalPadding = 50,
    this.progressHorizontalPadding = 48,
    this.progressBottomMargin = 40,
    this.launchBackgroundHex,
    this.launchIconPath,
    this.launchIconBackgroundHex,
    this.launchBrandingPath,
    this.imageOptimizer = const ImageOptimizerOptions(),
    this.androidPrewarm = true,
    this.androidGpuPrewarm = true,
    this.androidDeferStartup = true,
    this.androidComponentFactory = true,
  });

  /// Automatic image optimization settings.
  final ImageOptimizerOptions imageOptimizer;

  /// Pre-inflate and measure the Android splash view tree on a worker thread.
  final bool androidPrewarm;

  /// Pre-warm Skia/EGL shader & glyph cache offscreen after prewarm layout.
  final bool androidGpuPrewarm;

  /// Defer `androidx.startup.InitializationProvider` until after Frame 1.
  final bool androidDeferStartup;

  /// Use `SplashComponentFactory` + `SplashApplication` on API 28+ for earlier prewarm.
  final bool androidComponentFactory;

  /// Android launch mode. `null` (default) = "delay" mode: no system splash,
  /// the window stays translucent until the native splash is ready. A hex
  /// color = "system splash" mode: the Android launch window / Android 12+
  /// system splash is drawn immediately with this background color. `auto`
  /// uses the average color of the blurred background image when present.
  final String? launchBackgroundHex;

  /// Android 12+ system splash icon (project-relative image path).
  final String? launchIconPath;

  /// Android 12+ system splash icon background color.
  final String? launchIconBackgroundHex;

  /// Android 12+ system splash branding image (project-relative path).
  final String? launchBrandingPath;

  /// Native splash background color (6-digit hex, e.g. `#FFFFFF`).
  final String backgroundColorHex;

  /// Progress bar track color (6-digit hex).
  final String progressTrackColorHex;

  /// Progress bar fill color (6-digit hex).
  final String progressFillColorHex;

  /// Percentage label (`0%`–`100%`) text color (6-digit hex).
  final String percentTextColorHex;

  /// Whether to render the native progress bar.
  final bool showProgressBar;

  /// Whether to render the native percentage label.
  final bool showPercentText;

  /// Minimum time in milliseconds the native splash stays visible.
  final int minDurationMs;

  /// Safety timeout in milliseconds before the native splash auto-dismisses.
  final int maxTimeoutMs;

  /// Highest percent the native progress bar reaches (1-100).
  final int nativeProgressMax;

  /// Debug-only splash hold: `off`, `native` or `storyboard` (iOS).
  final String debugHold;

  /// Progress bar animation duration in milliseconds.
  final int progressAnimMs;

  /// `MethodChannel` name; must match `FlutterCustomNativeSplash.channelName`.
  final String channelName;

  /// Optional Android package name override (auto-detected if null).
  final String? androidPackageName;

  /// Optional Android drawable/mipmap resource override (e.g. `@drawable/splash_icon`).
  final String? androidSplashIcon;

  /// iOS `Assets.xcassets` image set name (defaults to `LaunchImage`).
  final String iosLaunchImageName;

  /// Optional `LaunchScreen.storyboard` background color override.
  final String? iosLaunchScreenBackgroundHex;

  /// Horizontal padding around the splash logo.
  final int logoHorizontalPadding;

  /// Horizontal padding around the progress bar.
  final int progressHorizontalPadding;

  /// Bottom margin for the progress bar and percentage label.
  final int progressBottomMargin;

  String get effectiveIosLaunchScreenBackgroundHex =>
      iosLaunchScreenBackgroundHex ?? backgroundColorHex;

  static ({int r, int g, int b}) parseHexRgb(String hex) {
    final cleaned = hex.trim().replaceFirst('#', '');
    if (cleaned.length != 6) {
      throw ArgumentError.value(
        hex,
        'hex',
        'Expected 6-digit hex color like #FFFFFF',
      );
    }
    final value = int.parse(cleaned, radix: 16);
    return (
      r: (value >> 16) & 0xFF,
      g: (value >> 8) & 0xFF,
      b: value & 0xFF,
    );
  }
}
