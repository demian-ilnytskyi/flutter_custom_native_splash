import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_custom_native_splash/flutter_custom_native_splash.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  unawaited(FlutterCustomNativeSplash.setProgress(25));
  await Future<void>.delayed(const Duration(milliseconds: 250));
  unawaited(FlutterCustomNativeSplash.setProgress(60));

  runApp(const ExampleApp());
  unawaited(FlutterCustomNativeSplash.setProgress(80));
  FlutterCustomNativeSplash.completeAfterFirstFrame();
}

class ExampleApp extends StatelessWidget {
  const ExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: Scaffold(
        body: Center(child: Text('Flutter loaded!')),
      ),
    );
  }
}
