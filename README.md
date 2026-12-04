# flutter_custom_native_splash

<p align="center">
  <a href="https://codecov.io/gh/demian-ilnytskyi/flutter_custom_native_splash"><img src="https://img.shields.io/codecov/c/github/demian-ilnytskyi/flutter_custom_native_splash" alt="coverage"></a>
  <a href="https://github.com/demian-ilnytskyi/flutter_custom_native_splash/actions/workflows/generate_code_coverate.yaml"><img src="https://img.shields.io/github/actions/workflow/status/demian-ilnytskyi/flutter_custom_native_splash/generate_code_coverate.yaml?event=push&branch=main&label=tests&logo=github" alt="tests"></a>
  <a href="https://github.com/demian-ilnytskyi/flutter_custom_native_splash/actions/workflows/ci.yaml"><img src="https://img.shields.io/github/actions/workflow/status/demian-ilnytskyi/flutter_custom_native_splash/ci.yaml?event=pull_request&label=Code%20Analysis%20%26%20Formatting&logo=github" alt="Code Analysis & Formatting"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue.svg" alt="license"></a>
</p>

Generate custom native iOS (`SplashViewController` + `LaunchScreen.storyboard` + `UIApplicationSceneManifest`) and Android (`SplashActivity` + `MainActivity` + XML progress bar) splash screens with real-time Flutter startup progress (`0%`–`100%`).

Full AI/LLM-friendly API & architecture reference in [`llms.txt`](llms.txt).

---

## Features

- **Real-time progress updates** — drive native progress bar and percentage label (`0%`–`100%`) directly from Dart during app initialization via `MethodChannel`.
- **Pre-warmed Android `FlutterEngine`** — `SplashActivity` caches a `FlutterEngine` and hands it off to `MainActivity` for instant transition once loading completes.
- **iOS `SceneDelegate` + `SplashViewController`** — updates `Info.plist`, `LaunchScreen.storyboard`, and `AppDelegate.swift` with smooth progress animations and automatic `AppIcon` fallback when `LaunchImage` is a placeholder.
- **Timing safeguards** — configurable `minDurationMs` (avoid flicker) and `maxTimeoutMs` (never hang if initialization stalls).
- **Idempotent generation** — safe to re-run when updating colors, timings, or channel configuration.
- **100% test coverage** on `lib/`, enforced via CI.

---

## Installation

```yaml
dependencies:
  flutter_custom_native_splash: ^1.0.0
```

---

## Usage

### 1. Configure `flutter_custom_native_splash.yaml` & generate

#### Option A: Auto-convert your Flutter splash screen (Recommended)

Create `flutter_custom_native_splash.yaml` in your app root:

```yaml
ios: true
android: true
flutter_splash: lib/pages/splash_page/splash_page.dart
channel_name: com.example.app/splash
```

Run:

```sh
dart run flutter_custom_native_splash:generate
```

The package automatically parses your Flutter splash widget (`Stack`, `Positioned`, `Column`, `Row`, `Center`, `Padding`, `DecoratedBox`, `ClipRRect`, `BackdropFilter`, `Text`, `Image.asset`, `SvgPicture.asset`, progress bars), resolves variables, imports, and `.tr()` strings, copies referenced assets, and generates native iOS & Android splash screens.

#### Option B: Simple YAML splash (no Dart file)

```yaml
ios: true
android: true
background_color: "#FFFFFF"
background_image: assets/images/bg.jpg
icon: assets/images/logo.png
title: My App
subtitle: Loading...
progress_bar: true
percent_text: true
channel_name: com.example.app/splash
```

#### Option C: CLI flags (without YAML)

```sh
dart run flutter_custom_native_splash:generate --channel=com.example.app/splash --bg=#FFFFFF
```

Supported CLI flags:
- `--root=<path>` — target Flutter project root (default: current directory)
- `--channel=<name>` — `MethodChannel` name
- `--bg=<#RRGGBB>` — 6-digit hex background color
- `--ios-only` — generate iOS files only
- `--android-only` — generate Android files only

#### Option B: Dart script (full configuration)

Create `tool/splash_config.dart`:

```dart
import 'dart:io';
import 'package:flutter_custom_native_splash/generator.dart';

void main() {
  SplashGenerator.generate(
    projectRoot: Directory.current.path,
    config: const SplashConfig(
      backgroundColorHex: '#FFFFFF',
      progressTrackColorHex: '#E5E7EB',
      progressFillColorHex: '#2563EB',
      percentTextColorHex: '#111827',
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

#### Skipping widgets in the native splash

Wrap anything that should only appear in the Flutter splash with `SplashIgnore` (like `Skeleton.ignore` in `skeletonizer`). The generator skips it; at runtime it just renders its child.

```dart
import 'package:flutter_custom_native_splash/flutter_custom_native_splash.dart';

Column(
  children: [
    const Logo(),
    SplashIgnore(child: Text('Tip: ...')),
  ],
)
```

### 2. Report Flutter startup progress

Set `FlutterCustomNativeSplash.channelName` to match `SplashConfig.channelName`, report progress milestones, and call `completeAfterFirstFrame()` after `runApp()`:

```dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_custom_native_splash/flutter_custom_native_splash.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  FlutterCustomNativeSplash.channelName = 'com.example.app/splash';

  FlutterCustomNativeSplash.setProgress(25);
  // Your async initialization...
  FlutterCustomNativeSplash.setProgress(60);

  runApp(const MyApp());
  FlutterCustomNativeSplash.setProgress(80);
  FlutterCustomNativeSplash.completeAfterFirstFrame();
}
```

See [`example/`](example) for a complete runnable Flutter app.

---

## Configuration (`SplashConfig`)

| Option | Default | Description |
| --- | --- | --- |
| `backgroundColorHex` | `'#FFFFFF'` | Native splash background color |
| `progressTrackColorHex` | `'#E5E7EB'` | Progress bar track color |
| `progressFillColorHex` | `'#111827'` | Progress bar fill color |
| `percentTextColorHex` | `'#111827'` | Percentage text color |
| `showProgressBar` | `true` | Show native progress bar |
| `showPercentText` | `true` | Show `0%`–`100%` label |
| `minDurationMs` | `1000` | Minimum splash display duration (ms) |
| `maxTimeoutMs` | `8000` | Auto-dismiss timeout (ms) |
| `progressAnimMs` | `220` | Progress bar animation duration (ms) |
| `channelName` | `'com.example.flutter_custom_native_splash/splash'` | `MethodChannel` name |
| `androidPackageName` | `null` | Override auto-detected Android package |
| `androidSplashIcon` | `null` | Override Android icon resource |
| `iosLaunchImageName` | `'LaunchImage'` | iOS `Assets.xcassets` image name |
| `iosLaunchScreenBackgroundHex` | `null` | Override `LaunchScreen.storyboard` background |
| `logoHorizontalPadding` | `50` | Horizontal padding around logo |
| `progressHorizontalPadding` | `48` | Horizontal padding around progress bar |
| `progressBottomMargin` | `40` | Bottom margin for progress UI |

---

## Test Coverage

This package maintains 100% line coverage on `lib/`, verified in CI on pull requests and pushes to `main`:

```sh
dart format --line-length 80 --output=none --set-exit-if-changed lib test
flutter analyze lib test
flutter test --coverage
```

---

## License

MIT — see [LICENSE](LICENSE).
