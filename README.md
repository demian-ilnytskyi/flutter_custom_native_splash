# flutter_custom_native_splash

<p align="center">
  <a href="https://codecov.io/gh/demian-ilnytskyi/flutter_custom_native_splash"><img src="https://img.shields.io/codecov/c/github/demian-ilnytskyi/flutter_custom_native_splash" alt="coverage"></a>
  <a href="https://github.com/demian-ilnytskyi/flutter_custom_native_splash/actions/workflows/generate_code_coverate.yaml"><img src="https://img.shields.io/github/actions/workflow/status/demian-ilnytskyi/flutter_custom_native_splash/generate_code_coverate.yaml?event=push&branch=main&label=tests&logo=github" alt="tests"></a>
  <a href="https://github.com/demian-ilnytskyi/flutter_custom_native_splash/actions/workflows/ci.yaml"><img src="https://img.shields.io/github/actions/workflow/status/demian-ilnytskyi/flutter_custom_native_splash/ci.yaml?event=pull_request&label=Code%20Analysis%20%26%20Formatting&logo=github" alt="Code Analysis & Formatting"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue.svg" alt="license"></a>
</p>

Generate custom native iOS (`SplashViewController` + `LaunchScreen.storyboard` +
`UIApplicationSceneManifest`) and Android (`SplashActivity` + `MainActivity` +
XML progress bar) splash screens with real-time Flutter startup progress
(`0%`–`100%`).

Full AI/LLM-friendly API & architecture reference in [`llms.txt`](llms.txt).

---

## Features

- **Real-time progress updates** — drive native progress bar and percentage
  label (`0%`–`100%`) directly from Dart during app initialization via
  `MethodChannel`.
- **Pre-warmed Android `FlutterEngine`** — `SplashActivity` caches a
  `FlutterEngine` and hands it off to `MainActivity` for instant transition once
  loading completes.
- **iOS `SceneDelegate` + `SplashViewController`** — updates `Info.plist`,
  `LaunchScreen.storyboard`, and `AppDelegate.swift` with smooth progress
  animations and automatic `AppIcon` fallback when `LaunchImage` is a
  placeholder.
- **Timing safeguards** — configurable `minDurationMs` (avoid flicker) and
  `maxTimeoutMs` (never hang if initialization stalls).
- **Idempotent generation** — safe to re-run when updating colors, timings, or
  channel configuration.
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
flutter_splash: lib/pages/splash_page/splash_page.dart # optional widget: path.dart:WidgetName (default: first widget in file)
debug_hold: off   # debug builds only: native (keep native splash) | storyboard (iOS: keep LaunchScreen)
channel_name: com.example.app/splash
```

Run:

```sh
dart run flutter_custom_native_splash:generate
```

The package automatically parses your Flutter splash widget (`Stack`,
`Positioned`, `Column`, `Row`, `Center`, `Padding`, `DecoratedBox`, `ClipRRect`,
`BackdropFilter`, `Text`, `Image.asset`, `SvgPicture.asset`, progress bars),
resolves variables, imports, and `.tr()` strings, copies referenced assets, and
generates native iOS & Android splash screens.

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
- `--screenshots[=<folder>]` — after generating, render Flutter / Android / iOS
  comparison screenshots (0%…100% frames + animated flows) into `<folder>`
  (default `screenshots`) and pixel-compare them. Can also be set in the YAML
  with `screenshots: screenshots`.

### Screenshots only

```sh
dart run flutter_custom_native_splash:screenshots --out=docs/splash --flavor=all
```

Options: `--root=<project>`, `--out=<folder>` (default `screenshots`),
`--flavor=<name|all>`. Output goes to
`<out>/<project>/<flavor>/{flutter,android,ios}`. Needs `python3` with Pillow;
iOS frames need macOS + Xcode (skipped elsewhere).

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

#### Android launch mode

Two ways to open the app on Android:

1. **Delay (default)** – no system splash. The window stays translucent until
   the native splash (with blurred or full images) is ready.
2. **System splash** – like `flutter_native_splash`. Set a background color to
   draw the launch window immediately:

```yaml
launch_background_color: "#FFFFFF" # or `auto`: average color of the blurred background image
launch_icon: assets/launcher/splash_icon.png # Android 12+ icon
launch_icon_background_color: "#FFFFFF" # Android 12+ icon background
launch_branding: assets/launcher/branding.png # Android 12+ branding image
```

Image loading speed is separate: `image_optimization.blur_placeholder: true`
shows tiny blurred images first, so the delay mode opens almost instantly.

#### Android cold-start optimizations

Enabled by default to minimize cold-start time to the first `SplashActivity`
frame without using a system `StartingWindow`. Disable any option in
`flutter_custom_native_splash.yaml` if needed:

```yaml
android_prewarm: true           # inflate, apply insets & measure splash off the main thread
android_gpu_prewarm: true       # warm Skia/EGL shader & glyph cache offscreen (API 29+)
android_defer_startup: true     # disable InitializationProvider at startup & init all androidx.startup components after Frame 1
android_component_factory: true # use SplashComponentFactory + SplashApplication (API 28+, skipped if host app defines its own)
```

#### Automatic image optimization

Splash images (PNG/JPG) are downscaled and recompressed when copied to the
native projects. Android gets WebP (needs `cwebp`, e.g. `brew install webp`;
otherwise PNG/JPEG), iOS gets JPEG for opaque images and PNG for transparent
ones. SVGs are left untouched. Images used at a small fixed size (a 70dp logo)
are shrunk to that size, because Android decodes bitmaps by pixel size, not file
size. Enabled by default; disable or tune it in
`flutter_custom_native_splash.yaml`:

```yaml
image_optimization: false # disable completely
# or
image_optimization:
  enabled: true
  quality: 80 # 1-100, WebP and JPEG
  ios_quality: 80 # JPEG quality on iOS (default: quality)
  max_width: 1920 # px; false keeps original dimensions
  fit_to_layout: true # shrink images used at a small explicit size
  density_scale: 4 # px per dp assumed for fit_to_layout (1-8)
  android_webp: true # false: keep PNG/JPEG on Android
  ios_format: auto # auto | jpeg | png | original
  effort: 6 # cwebp -m, 0 (fast) .. 6 (smallest)
  preset: photo # default | photo | picture | drawing | icon | text
  lossless: false # lossless WebP (much larger)
  alpha_quality: 100 # WebP transparency quality 0-100
  sharp_yuv: false # sharper but slower color conversion
  blur_placeholder: false # show a tiny blurred copy first, cross-fade to the full image
  blur_size: 32 # longest side of the placeholder in px
  blur_fade_ms: 0 # cross-fade ms; >0 delays the Flutter engine start by that long
  exclude: # copied untouched
    - assets/images/logo.png
  overrides: # per image, same keys as above
    assets/images/background.png:
      quality: 60
      max_width: 720
```

How small can it get? A full-screen photo is the floor: a 750x1620 background
goes from 2.4 MB PNG to ~200 KB WebP at quality 80, ~140 KB at 60, ~110 KB at
720 px wide. Use `quality` or `max_width` (globally or per image) to go further.

#### Skipping widgets in the native splash

Wrap anything that should only appear in the Flutter splash with `SplashIgnore`
(like `Skeleton.ignore` in `skeletonizer`). The generator skips it; at runtime
it just renders its child.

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

Set `FlutterCustomNativeSplash.channelName` to match `SplashConfig.channelName`,
report progress milestones, and call `completeAfterFirstFrame()` after
`runApp()`:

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

| Option                         | Default                                             | Description                                   |
| ------------------------------ | --------------------------------------------------- | --------------------------------------------- |
| `backgroundColorHex`           | `'#FFFFFF'`                                         | Native splash background color                |
| `progressTrackColorHex`        | `'#E5E7EB'`                                         | Progress bar track color                      |
| `progressFillColorHex`         | `'#111827'`                                         | Progress bar fill color                       |
| `percentTextColorHex`          | `'#111827'`                                         | Percentage text color                         |
| `showProgressBar`              | `true`                                              | Show native progress bar                      |
| `showPercentText`              | `true`                                              | Show `0%`–`100%` label                        |
| `minDurationMs`                | `1000`                                              | Minimum splash display duration (ms)          |
| `maxTimeoutMs`                 | `8000`                                              | Auto-dismiss timeout (ms)                     |
| `progressAnimMs`               | `220`                                               | Progress bar animation duration (ms)          |
| `channelName`                  | `'com.example.flutter_custom_native_splash/splash'` | `MethodChannel` name                          |
| `androidPackageName`           | `null`                                              | Override auto-detected Android package        |
| `androidSplashIcon`            | `null`                                              | Override Android icon resource                |
| `iosLaunchImageName`           | `'LaunchImage'`                                     | iOS `Assets.xcassets` image name              |
| `iosLaunchScreenBackgroundHex` | `null`                                              | Override `LaunchScreen.storyboard` background |
| `logoHorizontalPadding`        | `50`                                                | Horizontal padding around logo                |
| `progressHorizontalPadding`    | `48`                                                | Horizontal padding around progress bar        |
| `progressBottomMargin`         | `40`                                                | Bottom margin for progress UI                 |

---

## Test Coverage

This package maintains 100% line coverage on `lib/`, verified in CI on pull
requests and pushes to `main`:

```sh
dart format --line-length 80 --output=none --set-exit-if-changed lib test
flutter analyze lib test
flutter test --coverage
```

---

## Verify previews against real devices

Simulated previews (`dart run flutter_custom_native_splash:screenshots`) are
verified against real screenshots captured from a booted Android emulator and
iOS simulator (`PixelDiff` channel tolerance `8`, `maxDiffRatio <= 0.005`), in
both light and dark themes.

### Requirements

- A booted Android emulator (`adb devices`) and/or booted iOS simulator
  (`xcrun simctl list devices booted`)
- Python 3 with Pillow (`pip install pillow`) for preview rendering

### Local manual run

```sh
# Check all neutral corpus entries on both platforms
dart run flutter_custom_native_splash:real_capture --check

# Filter by entry, platform, or theme
dart run flutter_custom_native_splash:real_capture --check --entry=a1_tignes --platform=android --theme=light
```

`real_capture --check` builds the minimal host app in
`tool/real_capture/host_app/`, launches it with the debug-only freeze hook
(`splash_preview_percent` on Android under `FLAG_DEBUGGABLE`,
`-splashPreviewPercent` on iOS under `#if DEBUG`), captures screenshots into
`build/real/`, renders simulated previews at the captured device geometry
(`meta.json`), and writes `build/real/previews/report.md` plus `*_diff.png`
heatmaps (red pixels = delta > 8). It exits non-zero if any frame fails.

### Refreshing goldens & neutral corpus

```sh
# Refresh committed goldens in test/goldens/real/
dart run flutter_custom_native_splash:real_capture --out=test/goldens/real

# Refresh the neutral corpus in test/corpus/ from a local private manifest
dart run flutter_custom_native_splash:neutralize_corpus --from=tool/real_capture/private_corpus.yaml --to=test/corpus
```

### Dark mode

Configure `dark: auto | true | false` (default `auto`, enabled when the splash
page reads `Theme.of(context)` or `Brightness`) in
`flutter_custom_native_splash.yaml`. Dark mode generates
`res/layout-night/activity_splash.xml` + `values-night/` on Android and
`traitCollection.userInterfaceStyle == .dark` branching +
`Assets.xcassets/splash_bg.colorset` on iOS.

### GitHub Actions & publish gate

- Manual run: **Actions → Real preview check → Run workflow** (optional `entry`
  and `platform` inputs).
- Inspect the uploaded `real-preview-report-*` artifact for `report.md` and
  `*_diff.png` heatmaps.
- Consumer projects using `demian-ilnytskyi/workflows` can enable the gate in
  their CI or publish workflow with `run_native_splash_pixel_check: true`.

---

## License

MIT — see [LICENSE](LICENSE).
