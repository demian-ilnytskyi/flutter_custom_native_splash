import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Runtime controller for updating and dismissing the generated native splash.
abstract final class FlutterCustomNativeSplash {
  static const String defaultChannelName =
      'com.example.flutter_custom_native_splash/splash';

  /// Active [MethodChannel] name; must match `SplashConfig.channelName`.
  static String channelName = defaultChannelName;

  /// Latest loading percentage (`0`..`100`) synced between native and Flutter.
  static final ValueNotifier<int> percent = ValueNotifier<int>(0);

  static MethodChannel get _channel => MethodChannel(channelName);

  /// Registers a native-to-Flutter listener so [percent] updates from native.
  static void listen({MethodChannel? channel}) {
    (channel ?? _channel).setMethodCallHandler((call) async {
      if (call.method == 'onProgress') {
        final raw = call.arguments;
        if (raw is num) {
          percent.value = raw.round().clamp(0, 100);
        }
      }
    });
  }

  /// Reports Flutter startup progress (`0`..`100`) to the native splash UI.
  static void setProgress(int progress, {MethodChannel? channel}) {
    final clamped = progress.clamp(0, 100);
    percent.value = clamped;
    unawaited(_invoke('setProgress', clamped, channel));
  }

  /// Signals the native splash screen to finish and show the Flutter view.
  static void hide({MethodChannel? channel}) {
    unawaited(_invoke('hideSplash', null, channel));
  }

  static Future<void> _invoke(
    String method,
    Object? arguments,
    MethodChannel? channel,
  ) async {
    try {
      await (channel ?? _channel).invokeMethod<void>(method, arguments);
    } on MissingPluginException {
      // Native splash handler not attached (e.g. tests or other platforms).
    } on PlatformException {
      // Ignore platform channel errors during startup.
    }
  }

  /// Hides the native splash as soon as Flutter renders its first frame
  /// (with a short fallback for headless engines).
  static void completeAfterFirstFrame({MethodChannel? channel}) {
    var done = false;
    void complete() {
      if (done) return;
      done = true;
      setProgress(100, channel: channel);
      hide(channel: channel);
    }

    WidgetsBinding.instance.addPostFrameCallback((_) => complete());
    Timer(const Duration(milliseconds: 200), complete);
  }
}
