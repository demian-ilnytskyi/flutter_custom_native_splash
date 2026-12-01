# flutter_custom_native_splash

Generate custom native iOS (`SplashViewController` + `LaunchScreen.storyboard` + `UIApplicationSceneManifest`) and Android (`SplashActivity` + `MainActivity` + XML progress bar) splash screens with real-time Flutter startup progress (`0%`–`100%`).

## Usage

### 1. Generate native splash files from Dart

Create a Dart script (e.g. `tool/splash_config.dart`):

```dart
import 'dart:io';
import 'package:flutter_custom_native_splash/generator.dart';

void main() {
  SplashGenerator.generate(
    projectRoot: Directory.current.path,
    config: const SplashConfig(
      backgroundColorHex: '#FFFFFF',
      progressTrackColorHex: '#E5E7EB',
      progressFillColorHex: '#111827',
      channelName: 'com.example.app/splash',
      minDurationMs: 1000,
      maxTimeoutMs: 8000,
    ),
  );
}
```

Run:

```sh
dart run tool/splash_config.dart
```

Or run the built-in CLI:

```sh
dart run flutter_custom_native_splash:generate --channel=com.example.app/splash
```

### 2. Report Flutter startup progress

```dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_custom_native_splash/flutter_custom_native_splash.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  FlutterCustomNativeSplash.configure(channelName: 'com.example.app/splash');
  unawaited(FlutterCustomNativeSplash.setProgress(25));

  // Your async initialization...
  unawaited(FlutterCustomNativeSplash.setProgress(60));

  runApp(const MyApp());
  unawaited(FlutterCustomNativeSplash.setProgress(80));
  FlutterCustomNativeSplash.completeAfterFirstFrame(startPercent: 80);
}
```
