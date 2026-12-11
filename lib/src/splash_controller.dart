import 'dart:async';

import 'package:flutter/foundation.dart';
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

  /// How long [percent] takes to run from the native maximum to `100` once
  /// the native splash has handed over to Flutter.
  static Duration flutterRamp = const Duration(milliseconds: 1500);

  static Timer? _ramp;

  static MethodChannel get _channel => MethodChannel(channelName);

  static void _startRamp() {
    _ramp?.cancel();
    final from = percent.value;
    if (from >= 100) return;
    const tick = Duration(milliseconds: 16);
    _ramp = Timer.periodic(tick, (timer) {
      final f = flutterRamp.inMicroseconds == 0
          ? 1.0
          : (timer.tick * tick.inMicroseconds / flutterRamp.inMicroseconds)
              .clamp(0.0, 1.0);
      percent.value = (from + (100 - from) * f).round();
      if (f >= 1) timer.cancel();
    });
  }

  /// Stops the automatic [percent] ramp started after the native hand-over.
  @visibleForTesting
  static void cancelRamp() => _ramp?.cancel();

  /// Registers a native-to-Flutter listener so [percent] updates from native.
  static void listen({MethodChannel? channel}) {
    (channel ?? _channel).setMethodCallHandler((call) async {
      if (call.method == 'onProgress') {
        final raw = call.arguments;
        if (raw is num) {
          percent.value = raw.round().clamp(0, 100);
        }
      } else if (call.method == 'splashHidden') {
        _startRamp();
      }
    });
  }

  /// Reports Flutter startup progress (`0`..`100`) to the native splash UI.
  static void setProgress(int progress, {MethodChannel? channel}) {
    final clamped = progress.clamp(0, 100);
    _ramp?.cancel();
    percent.value = clamped;
    unawaited(_invoke('setProgress', clamped, channel));
  }

  /// Signals the native splash screen to finish and show the Flutter view.
  static void hide({MethodChannel? channel}) {
    unawaited(_invoke('hideSplash', null, channel));
    if (defaultTargetPlatform != TargetPlatform.iOS) _startRamp();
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

  static int _pendingImages(ImageCache cache) {
    try {
      // ignore: avoid_dynamic_calls -- `statistics` needs a newer Flutter SDK.
      final pending = (cache as dynamic).statistics.pendingImageCount;
      return pending is int ? pending : 0;
      // ignore: avoid_catches_without_on_clauses -- any failure means unknown.
    } catch (_) {
      return 0;
    }
  }

  /// Hides the native splash after Flutter renders its first frame and every
  /// image requested by that frame has finished loading (so the overlay never
  /// reveals a half-drawn Flutter splash). Also starts listening for native
  /// events. A fallback timer hides it if images never settle.
  static void completeAfterFirstFrame({
    MethodChannel? channel,
    Duration imageTimeout = const Duration(seconds: 3),
  }) {
    listen(channel: channel);
    var done = false;
    Timer? fallback;
    void complete() {
      if (done) return;
      done = true;
      fallback?.cancel();
      unawaited(_invoke('setProgress', 100, channel));
      hide(channel: channel);
    }

    final binding = WidgetsBinding.instance;
    binding.addPostFrameCallback((_) {
      final cache = PaintingBinding.instance.imageCache;
      final deadline = DateTime.now().add(imageTimeout);
      var idle = 0;
      void check() {
        if (done) return;
        idle = _pendingImages(cache) == 0 ? idle + 1 : 0;
        if (idle >= 12 || DateTime.now().isAfter(deadline)) {
          binding
            ..addPostFrameCallback((_) => complete())
            ..scheduleFrame();
          return;
        }
        Timer(const Duration(milliseconds: 16), check);
      }

      check();
    });
    fallback =
        Timer(imageTimeout + const Duration(milliseconds: 500), complete);
  }
}
