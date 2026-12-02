/// Marks a widget constructor parameter or field as the loading percentage
/// (`0..100`) so the `flutter_custom_native_splash` generator can trace
/// where the progress indicator and percent text live without changing runtime
/// widget instantiation.
class SplashPercent {
  const SplashPercent();
}

/// Shorthand annotation for [SplashPercent].
const SplashPercent splashPercent = SplashPercent();

/// Alias annotation for [SplashPercent].
const SplashPercent splash = SplashPercent();
