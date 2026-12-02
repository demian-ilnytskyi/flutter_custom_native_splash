import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_custom_native_splash/flutter_custom_native_splash.dart';

/// Example app demonstrating `flutter_custom_native_splash`:
///
/// 1. Generate native iOS & Android splash files from the `example/` directory:
///    ```sh
///    dart run flutter_custom_native_splash:generate \
///      --channel-name=com.example.example/splash \
///      --bg=#FFFFFF \
///      --fill=#2563EB
///    ```
/// 2. Set [FlutterCustomNativeSplash.channelName] to match `--channel-name`.
/// 3. Report startup milestones with [FlutterCustomNativeSplash.setProgress].
/// 4. Call [FlutterCustomNativeSplash.completeAfterFirstFrame] after `runApp`
///    to ramp remaining progress to 100% and dismiss the native splash.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Must match `SplashConfig.channelName` passed to the generator CLI.
  FlutterCustomNativeSplash.channelName = 'com.example.example/splash';

  // Report staged initialization progress to the native splash UI.
  await FlutterCustomNativeSplash.setProgress(15);
  await _initializeDependencies();
  await FlutterCustomNativeSplash.setProgress(50);
  await _warmUpCaches();
  await FlutterCustomNativeSplash.setProgress(80);

  runApp(const ExampleApp());

  // Wait for the first Flutter frame, ramp 80% -> 100%, then hide splash.
  FlutterCustomNativeSplash.completeAfterFirstFrame(
    stepPercent: 5,
    tickInterval: const Duration(milliseconds: 50),
  );
}

Future<void> _initializeDependencies() =>
    Future<void>.delayed(const Duration(milliseconds: 250));

Future<void> _warmUpCaches() =>
    Future<void>.delayed(const Duration(milliseconds: 250));

class ExampleApp extends StatelessWidget {
  const ExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Custom Native Splash Example',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2563EB)),
        useMaterial3: true,
      ),
      home: const SplashDemoPage(),
    );
  }
}

class SplashDemoPage extends StatefulWidget {
  const SplashDemoPage({super.key});

  @override
  State<SplashDemoPage> createState() => _SplashDemoPageState();
}

class _SplashDemoPageState extends State<SplashDemoPage> {
  double _progress = 100;
  String _status = 'Native splash completed after first frame.';

  Future<void> _sendProgress(int value) async {
    setState(() {
      _progress = value.toDouble();
      _status = 'Sent setProgress($value) to native channel.';
    });
    await FlutterCustomNativeSplash.setProgress(value);
  }

  Future<void> _hideSplash() async {
    setState(() {
      _status = 'Sent hideSplash to native channel.';
    });
    await FlutterCustomNativeSplash.hide();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Custom Native Splash Example')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Channel: ${FlutterCustomNativeSplash.channelName}',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(
              '${_progress.round()}%',
              style: Theme.of(context).textTheme.displaySmall,
              textAlign: TextAlign.center,
            ),
            Slider(
              value: _progress,
              max: 100,
              divisions: 20,
              label: '${_progress.round()}%',
              onChanged: (value) => _sendProgress(value.round()),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => _sendProgress(50),
              child: const Text('Set Progress 50%'),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: _hideSplash,
              child: const Text('Hide Native Splash'),
            ),
            const SizedBox(height: 24),
            Text(
              _status,
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
