/// Configuration for generating custom native iOS and Android splash screens.
class SplashConfig {
  const SplashConfig({
    this.backgroundColorHex = '#FFFFFF',
    this.progressTrackColorHex = '#E5E7EB',
    this.progressFillColorHex = '#111827',
    this.percentTextColorHex = '#111827',
    this.showProgressBar = true,
    this.showPercentText = true,
    this.minDurationMs = 1000,
    this.maxTimeoutMs = 8000,
    this.progressAnimMs = 220,
    this.channelName = 'com.example.flutter_custom_native_splash/splash',
    this.androidPackageName,
    this.androidSplashIcon,
    this.iosLaunchImageName = 'LaunchImage',
    this.iosLaunchScreenBackgroundHex,
    this.logoHorizontalPadding = 50,
    this.progressHorizontalPadding = 48,
    this.progressBottomMargin = 40,
  });

  final String backgroundColorHex;
  final String progressTrackColorHex;
  final String progressFillColorHex;
  final String percentTextColorHex;
  final bool showProgressBar;
  final bool showPercentText;
  final int minDurationMs;
  final int maxTimeoutMs;
  final int progressAnimMs;
  final String channelName;
  final String? androidPackageName;
  final String? androidSplashIcon;
  final String iosLaunchImageName;
  final String? iosLaunchScreenBackgroundHex;
  final int logoHorizontalPadding;
  final int progressHorizontalPadding;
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
