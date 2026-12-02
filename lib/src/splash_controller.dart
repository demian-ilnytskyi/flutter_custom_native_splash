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

  /// Builds a splash widget that receives live loading `percent` (`0`..`100`).
  static Widget builder({
    required Widget Function(BuildContext context, int percent) builder,
    Key? key,
    MethodChannel? channel,
  }) {
    listen(channel: channel);
    return ValueListenableBuilder<int>(
      key: key,
      valueListenable: percent,
      builder: (context, value, _) => builder(context, value),
    );
  }

  /// Reports Flutter startup progress (`0`..`100`) to the native splash UI.
  static Future<void> setProgress(
    int progress, {
    MethodChannel? channel,
  }) async {
    final clamped = progress.clamp(0, 100);
    percent.value = clamped;
    try {
      await (channel ?? _channel).invokeMethod<void>('setProgress', clamped);
    } on MissingPluginException {
      // Native splash handler not attached (e.g. tests or other platforms).
    } on PlatformException {
      // Ignore platform channel errors during startup.
    }
  }

  /// Signals the native splash screen to finish and show the Flutter view.
  static Future<void> hide({MethodChannel? channel}) async {
    try {
      await (channel ?? _channel).invokeMethod<void>('hideSplash');
    } on MissingPluginException {
      // Native splash handler not attached (e.g. tests or other platforms).
    } on PlatformException {
      // Ignore platform channel errors during startup.
    }
  }

  /// Waits for the first Flutter frame (with a fallback if engine is headless),
  /// ramps [startPercent] -> 100%, then hides the native splash.
  static void completeAfterFirstFrame({
    int startPercent = 80,
    int stepPercent = 2,
    Duration tickInterval = const Duration(milliseconds: 100),
    MethodChannel? channel,
  }) {
    var started = false;
    void startRamp() {
      if (started) return;
      started = true;
      var current = startPercent.clamp(0, 99);
      Timer.periodic(tickInterval, (timer) async {
        current += stepPercent;
        if (current < 100) {
          unawaited(setProgress(current, channel: channel));
          return;
        }
        timer.cancel();
        await hide(channel: channel);
      });
    }

    WidgetsBinding.instance.addPostFrameCallback((_) => startRamp());
    Timer(tickInterval * 2, startRamp);
  }
}
