import 'dart:async';

import 'package:example/screens/basic_2_screen.dart';
import 'package:example/screens/basic_screen.dart';
// Preserve compatibility with Flutter < 3.47 (pre-material_ui split).
// ignore: deprecated_member_use, migrate_design_widgets
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_custom_native_splash/flutter_custom_native_splash.dart';

/// Example app demonstrating `flutter_custom_native_splash`:
///
/// 1. Generate native iOS & Android splash files from the `example/` directory:
///    ```sh
///    dart run flutter_custom_native_splash:generate \
///      --channel=com.example.example/splash \
///      --bg=#FFFFFF
///    ```
/// 2. Set [FlutterCustomNativeSplash.channelName] to match `--channel`.
/// 3. Call [FlutterCustomNativeSplash.completeAfterFirstFrame] after `runApp`
///    to ramp remaining progress to 100% and dismiss the native splash.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Must match `SplashConfig.channelName` passed to the generator CLI.
  FlutterCustomNativeSplash.channelName = 'com.example.example/splash';

  // Example-only delay so you can see the native splash progress before
  // Flutter renders its first frame.
  await Future<void>.delayed(const Duration(seconds: 2));

  runApp(const ExampleApp());

  // Hide native splash as soon as the first Flutter frame is ready.
  FlutterCustomNativeSplash.completeAfterFirstFrame();
}

class ExampleApp extends StatelessWidget {
  const ExampleApp({super.key, this.flavor});

  /// Active flavor name (`basic`, `basic_2`, ...). Defaults to Flutter's
  /// `--flavor` ([appFlavor]) or `'basic'`.
  final String? flavor;

  String get _resolvedFlavor => flavor ?? appFlavor ?? 'basic';

  Widget _buildHome() {
    switch (_resolvedFlavor) {
      case 'basic_2':
        return const Basic2SplashPage();
      case 'basic':
      default:
        return const SplashDemoPage();
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Custom Native Splash Example',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2563EB)),
        useMaterial3: true,
      ),
      home: _buildHome(),
    );
  }
}
