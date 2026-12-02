# Flutter-to-Native Splash Converter Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Rebuild `flutter_custom_native_splash` to read `flutter_custom_native_splash.yaml` and automatically convert either a referenced Flutter `splash_page.dart` (including layout widgets, variables, expressions, imports, translations, and assets) or simple YAML fields into pixel-accurate native iOS and Android splash screens, backed by 100%-coverage unit tests and a pixel-perfect screenshot verification workflow.

**Architecture:** A YAML config loader selects either Mode 1 (`DartAstParser` using `package:analyzer` to walk the Flutter splash file, follow host `lib/` imports, evaluate variables/expressions/translations, and emit a `SplashScreenIr` tree) or Mode 2 (`SimpleConfigBuilder` from YAML fields). `AssetCopier` copies/converts referenced images and SVGs into `ios/Runner/Assets.xcassets` and `android/app/src/main/res/drawable`, and `IosSplashGenerator` / `AndroidSplashGenerator` render the IR tree into native Swift/Storyboard and Kotlin/XML code when `ios`/`android` are enabled.

**Tech Stack:** Dart `>=3.0.0 <4.0.0`, Flutter `>=3.16.0`, `analyzer`, `yaml`, `path`, `image`, `very_good_analysis`.

**Spec:** [docs/superpowers/specs/2026-12-02-flutter-to-native-splash-design.md](file:///Volumes/External/own_projects/libraries/flutter/flutter_custom_native_splash/docs/superpowers/specs/2026-12-02-flutter-to-native-splash-design.md)

## Global Constraints

- Must compile and pass tests on Flutter `3.16.0` (Dart `3.2.0`) and `3.47.8` (use `any` or compatible lower bounds for `analyzer`, `yaml`, `path`, `image`, `very_good_analysis`).
- 100% line coverage on `lib/**` enforced by `ci.yaml` and `generate_code_coverate.yaml`.
- `dart format --line-length 80 --output=none --set-exit-if-changed lib test` and `flutter analyze` must pass with 0 issues.
- Mode 1 (`flutter_splash: <path>`) requires zero `widget:`, `variables:`, or `overrides:` keys in YAML.
- Preserve existing `SplashConfig`, `SplashGenerator.generate`, and `FlutterCustomNativeSplash` runtime APIs.

## Review Focus

- Cyclic or missing imports when `DartAstParser` follows `package:<app>/...` or relative imports in a host project — must detect cycles via visited-file set and fall back gracefully without infinite recursion.
- Invalid Android resource names from asset paths (hyphens, uppercase, leading digits, nested subdirs like `assets/images/welcome-bg.jpg`) — must normalize to `[a-z0-9_]` and avoid collisions.
- Missing translation files or unresolved `.tr()` keys — must fall back to the key string instead of throwing.
- `ios: false` or `android: false` in YAML — must skip all file writes and asset copies for the disabled platform.
- Pixel-diff comparison on slightly different screen resolutions or anti-aliasing — must resize/normalize before computing per-pixel diff and SSIM/MAE.

---

### Task 1: Dependencies & YAML Config Loader

**Files:**
- Modify: `pubspec.yaml`
- Create: `lib/src/yaml_config.dart`
- Test: `test/yaml_config_test.dart`

**Interfaces:**
- Produces: `YamlSplashConfig` (`ios`, `android`, `flutterSplashPath`, `channelName`, `minDurationMs`, `maxTimeoutMs`, `progressAnimMs`, `backgroundColorHex`, `backgroundImage`, `icon`, `title`, `subtitle`, `showProgressBar`, `showPercentText`, `progressTrackColorHex`, `progressFillColorHex`, `percentTextColorHex`), `YamlSplashConfig.fromYamlString(String content)` and `YamlSplashConfig.loadFromProject(String projectRoot)`.

- [ ] **Step 1: Add dependencies to `pubspec.yaml`** (`analyzer: any`, `image: any`, `path: any`, `yaml: any`) and run `flutter pub get`.
- [ ] **Step 2: Write failing tests in `test/yaml_config_test.dart`** for Mode 1 (`flutter_splash` + `ios: false`), Mode 2 (simple `icon`, `background_image`, `background_color`, `title`, `subtitle`, `progress_bar`), defaults, and missing file error.
- [ ] **Step 3: Run `flutter test test/yaml_config_test.dart`** — verify FAIL.
- [ ] **Step 4: Implement `lib/src/yaml_config.dart`** (`YamlSplashConfig`, `fromYamlString`, `loadFromProject`).
- [ ] **Step 5: Run `flutter test test/yaml_config_test.dart`** — verify PASS.

---

### Task 2: Platform-Agnostic Splash UI IR & Simple Config Builder

**Files:**
- Create: `lib/src/splash_ir.dart`
- Test: `test/splash_ir_test.dart`

**Interfaces:**
- Produces: `SplashScreenIr` (`root: SplashNode`, `backgroundColorHex: String`, `assets: Set<String>`), `SplashEdgeInsets`, `SplashColor`, `SplashTextStyle`, and `SplashNode` sealed hierarchy (`StackNode`, `PositionedNode`, `FlexNode`, `CenterNode`, `AlignNode`, `PaddingNode`, `SizedBoxNode`, `ExpandedNode`, `SafeAreaNode`, `DecoratedBoxNode`, `ClipRRectNode`, `BlurNode`, `TextNode`, `ImageAssetNode`, `SvgAssetNode`, `ProgressBarNode`, `PercentTextNode`), plus `SimpleConfigBuilder.build(YamlSplashConfig config) -> SplashScreenIr`.

- [ ] **Step 1: Write failing tests in `test/splash_ir_test.dart`** verifying IR construction, `collectAssets()`, and `SimpleConfigBuilder.build()` with `icon`, `background_image`, `title`, `subtitle`, `progress_bar`, `percent_text`.
- [ ] **Step 2: Run `flutter test test/splash_ir_test.dart`** — verify FAIL.
- [ ] **Step 3: Implement `lib/src/splash_ir.dart`** with sealed `SplashNode` classes and `SimpleConfigBuilder`.
- [ ] **Step 4: Run `flutter test test/splash_ir_test.dart`** — verify PASS.

---

### Task 3: Dart AST → Splash UI IR Converter & Project Resolver

**Files:**
- Create: `lib/src/dart_splash_parser.dart`
- Test: `test/dart_splash_parser_test.dart`

**Interfaces:**
- Consumes: `SplashScreenIr` and `SplashNode` hierarchy from `lib/src/splash_ir.dart`.
- Produces: `DartSplashParser.parseFile({required String projectRoot, required String filePath}) -> SplashScreenIr`.

- [ ] **Step 1: Write failing tests in `test/dart_splash_parser_test.dart`** using a multi-file temp Flutter project fixture modeled on `pistemapper-flutter/lib/pages/splash_page/splash_page.dart`:
  - `SplashPage` -> `_SplashPageView` (unwraps `BlocListener` & `Theme`) -> `BackgroundImage` (imported widget) -> `Scaffold` -> `SafeArea` -> `_SplashBody` (`Column`, `Expanded`, `Center`, `Padding`, `ClipRRect`, `BackdropFilter`, `DecoratedBox`, `Logo` imported widget, `Text` with `.tr()` resolved from `assets/translations/en.json`, `TweenAnimationBuilder` + `FractionallySizedBox` progress bar, `Row` + `SvgPicture.asset` tip card)
  - `_VarsitySplashBody` (`Stack`, `Positioned` with `padding.top + 30` and `size.height * 0.665 - 29`, `AppTextStyles.fontFamily` imported constant, `15.sp`/`48.w`/`6.h`/`100.r` screenutil extensions)
  - Local/top-level `const`/`final` variables, cyclic import guard, missing file `StateError`.
- [ ] **Step 2: Run `flutter test test/dart_splash_parser_test.dart`** — verify FAIL.
- [ ] **Step 3: Implement `lib/src/dart_splash_parser.dart`** using `package:analyzer` (`parseString`), import graph loader (`package:<name>/...` via `pubspec.yaml` + relative paths), expression/variable evaluator, translation JSON loader, and widget-to-`SplashNode` mapper.
- [ ] **Step 4: Run `flutter test test/dart_splash_parser_test.dart`** — verify PASS.

---

### Task 4: Asset Collector & Copier

**Files:**
- Create: `lib/src/asset_copier.dart`
- Test: `test/asset_copier_test.dart`

**Interfaces:**
- Consumes: `SplashScreenIr.assets`.
- Produces: `AssetMapping` (`iosNames: Map<String, String>`, `androidDrawables: Map<String, String>`, `copiedFiles: List<String>`), `AssetCopier.copyAssets({required String projectRoot, required Set<String> assetPaths, required bool includeIos, required bool includeAndroid}) -> AssetMapping`, `AssetCopier.sanitizeAndroidName(String assetPath) -> String`.

- [ ] **Step 1: Write failing tests in `test/asset_copier_test.dart`** verifying raster (`.png`/`.jpg`) and `.svg` copying to `ios/Runner/Assets.xcassets/<name>.imageset/` (or `Runner/SplashAssets/`) and `android/app/src/main/res/drawable/<sanitized>`, resource name sanitization, collision avoidance, and `includeIos: false` / `includeAndroid: false`.
- [ ] **Step 2: Run `flutter test test/asset_copier_test.dart`** — verify FAIL.
- [ ] **Step 3: Implement `lib/src/asset_copier.dart`** (with pure-Dart SVG-to-Android VectorDrawable `<vector>` converter for basic `<svg>`/`<path>`/`<rect>`/`<circle>` elements + iOS `.imageset` / bundle copy).
- [ ] **Step 4: Run `flutter test test/asset_copier_test.dart`** — verify PASS.

---

### Task 5: Native iOS & Android IR Renderers + CLI Wiring

**Files:**
- Modify: `lib/src/ios_generator.dart`
- Modify: `lib/src/android_generator.dart`
- Modify: `lib/src/splash_generator.dart`
- Modify: `lib/generator.dart`
- Modify: `bin/generate.dart`
- Test: `test/flutter_custom_native_splash_test.dart`

**Interfaces:**
- Consumes: `YamlSplashConfig`, `SplashScreenIr`, `AssetMapping`.
- Produces: `SplashGenerator.generateFromYaml({required String projectRoot, String? configPath}) -> GenerationResult`, `SplashGenerator.generateFromIr({required String projectRoot, required SplashScreenIr ir, SplashConfig config, bool includeIos, bool includeAndroid}) -> GenerationResult`.

- [ ] **Step 1: Write failing tests in `test/flutter_custom_native_splash_test.dart`** for `generateFromYaml` (both Mode 1 `flutter_splash` and Mode 2 simple YAML, plus `ios: false` / `android: false`), verifying generated `AppDelegate.swift` (`SplashViewController` renders `UIVisualEffectView`, `UIImageView`, `UILabel`, `UIProgressView`/bar, `NSLayoutConstraint`), `LaunchScreen.storyboard`, `SplashActivity.kt`, and `res/layout/activity_splash.xml` / drawables.
- [ ] **Step 2: Run `flutter test test/flutter_custom_native_splash_test.dart`** — verify FAIL.
- [ ] **Step 3: Implement IR rendering in `IosSplashGenerator`, `AndroidSplashGenerator`, `SplashGenerator`, and update `bin/generate.dart`** to load `flutter_custom_native_splash.yaml` when present (falling back to CLI flags when absent).
- [ ] **Step 4: Run `flutter test`** — verify all tests PASS.

---

### Task 6: Pixel-Perfect Screenshot Comparison Utility, Golden Tests & CI Workflow

**Files:**
- Create: `lib/src/pixel_diff.dart`
- Create: `tool/pixel_perfect_verify.dart`
- Create: `test/pixel_perfect_test.dart`
- Create: `.github/workflows/pixel_perfect_test.yaml`

**Interfaces:**
- Produces: `PixelDiffResult` (`diffRatio: double`, `maxChannelDelta: int`, `width: int`, `height: int`, `passed: bool`), `PixelDiff.comparePngBytes(Uint8List expectedPng, Uint8List actualPng, {double maxDiffRatio = 0.02}) -> PixelDiffResult`.

- [ ] **Step 1: Write failing tests in `test/pixel_perfect_test.dart`**:
  - Unit tests for `PixelDiff.comparePngBytes` (identical PNGs -> `diffRatio == 0.0`, shifted/mismatched color -> `passed == false`, different dimensions -> normalized resize comparison).
  - Flutter widget golden/screenshot test rendering the `pistemapper-flutter`-style splash screen via `RepaintBoundary.toImage()` and asserting non-empty valid PNG + layout/pixel color probes at card, progress bar, and tip card regions.
- [ ] **Step 2: Run `flutter test test/pixel_perfect_test.dart`** — verify FAIL.
- [ ] **Step 3: Implement `lib/src/pixel_diff.dart`** (using `package:image`), `tool/pixel_perfect_verify.dart` (CLI runner that captures Flutter golden + iOS Simulator `xcrun simctl io booted screenshot` + Android Emulator `adb exec-out screencap -p` and runs `PixelDiff`), and `.github/workflows/pixel_perfect_test.yaml` (runs on `workflow_dispatch` and `release: types: [published, created]` / pre-publish check on `macos-latest`).
- [ ] **Step 4: Run `dart format --line-length 80 --output=none --set-exit-if-changed lib test && flutter analyze && flutter test --coverage`** — verify 0 lints, all tests PASS, and 100.00% coverage on `lib/`.
- [ ] **Step 5: Update `llms.txt`, `README.md`, and `example/`** with `flutter_custom_native_splash.yaml` examples, then commit and push.
