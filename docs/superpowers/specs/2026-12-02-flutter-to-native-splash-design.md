# Design: YAML-Driven Flutter-to-Native Splash Converter & Pixel-Perfect Verification

**Date:** 2026-12-02
**Status:** Proposed (awaiting approval)

---

## 1. Intent & Why

Currently `flutter_custom_native_splash` only generates a hardcoded template (centered logo + bottom progress bar + percentage label). Users want to design their splash screen once in Flutter (or configure a simple splash in YAML) and have the package automatically convert it into pixel-accurate native iOS and Android splash screens—including layout, styling, variables, and assets—verified by both 100%-coverage unit tests and automated/manual pixel-perfect screenshot comparison.

## 2. Goals

1. **YAML configuration (`flutter_custom_native_splash.yaml`)**:
   - Enable/disable platforms independently (`ios: true/false`, `android: true/false`).
   - Mode 1 (**Flutter Splash Conversion**): user only sets `flutter_splash: lib/pages/splash_page/splash_page.dart` in YAML—no `widget:`, `variables:`, or `overrides:` required. The package automatically:
     - Detects the entry `StatelessWidget`/`StatefulWidget` in the target file.
     - Follows relative and `package:<app>/...` imports within the host project to resolve custom widgets (e.g. `Logo`, `BackgroundImage`), styles, and constants (`AppTextStyles`, `FlavorConfig`, etc.).
     - Resolves localization calls (`.tr()`) from the host project's translation files when present.
   - Mode 2 (**Simple YAML Splash**): when `flutter_splash` is omitted, allow configuring `background_color`, `background_image`, `icon`, `title`, `subtitle`, `progress_bar`, `percent_text`, timings (`min_duration_ms`, `max_timeout_ms`), and `channel_name` directly in YAML.
2. **Dart AST → Native UI IR Converter (`package:analyzer`)**:
   - Parse target Flutter widget file(s) without compiling the host app.
   - Support layout & visual widgets: `Scaffold`, `SafeArea`, `Stack`, `Positioned`, `Column`, `Row`, `Center`, `Align`, `Padding`, `SizedBox`, `Expanded`, `Spacer`, `DecoratedBox`, `Container`, `ClipRRect`, `BackdropFilter` (blur), `Text`, `Image.asset`, `SvgPicture.asset`, `LinearProgressIndicator`, `TweenAnimationBuilder` + `FractionallySizedBox` (mapped to native animated progress bar).
   - Resolve `const`/`final` variables, imported constants/widgets across project files, `Color(0xAARRGGBB)`, `Colors.*`, `EdgeInsets.*`, `BorderRadius.*`, `TextStyle`, `MediaQuery.paddingOf`/`sizeOf`, `flutter_screenutil` (`.w`/`.h`/`.r`/`.sp`), arithmetic expressions (`size.height * 0.665 - 29`), `.tr()` strings from host translation files, and `if`/`? :` branches automatically.
3. **Automatic Asset & Font Copying**:
   - Collect all `assets/...` images (`.png`, `.jpg`, `.webp`) and `.svg` files referenced by the splash screen or YAML.
   - Copy/transform them into `ios/Runner/Assets.xcassets/` (or `Runner/` bundle) and `android/app/src/main/res/drawable*/` (sanitizing filenames and converting `.svg` to Android VectorDrawable or raster PNG).
4. **Native iOS & Android IR Renderers**:
   - **iOS**: Generate `LaunchScreen.storyboard` (static initial frame matching the native splash) + `AppDelegate.swift` (`SplashViewController` with Auto Layout constraints, `UIImageView`, `UIVisualEffectView` blur, `UILabel`, animated progress bar, `MethodChannel`).
   - **Android**: Generate `activity_splash.xml` / programmatic `SplashActivity.kt` view tree (ConstraintLayout/FrameLayout/LinearLayout, rounded drawables, blur/translucent card, `TextView`, animated `ProgressBar`, `MethodChannel`, pre-warmed `FlutterEngine` handoff to `MainActivity.kt`).
5. **Dual-Tier Testing**:
   - **Tier 1 (Unit & Generator Tests — 100% coverage)**: `test/` includes a `splash_page` fixture modeled on `pistemapper-flutter/lib/pages/splash_page/splash_page.dart`, asserting exact IR tree, resolved variables, copied assets, and generated Swift/Kotlin/XML/Storyboard output. Runs in `ci.yaml` and `generate_code_coverate.yaml`.
   - **Tier 2 (Pixel-Perfect Screenshot Verification)**: A dedicated workflow (`.github/workflows/pixel_perfect_test.yaml`, runnable on `workflow_dispatch` and before release/publish) + local CLI script that:
     1. Renders the Flutter splash widget golden/screenshot.
     2. Builds & launches the `example/` app on iOS Simulator (`macos-latest`) and Android Emulator, capturing native splash screenshots before Flutter hides it.
     3. Computes normalized pixel-diff / SSIM between Flutter, iOS, and Android screenshots and fails if diff exceeds tolerance.

## 3. Non-Goals

- Arbitrary stateful/imperative Dart execution (e.g., `BlocListener`, network calls, `Navigator`, custom `CustomPainter` paths) inside the static AST converter—non-visual wrappers like `BlocListener` are automatically unwrapped to their `child`.
- Live hot-reload of native splash screens without rebuilding the native iOS/Android app.

## 4. Approaches Considered

| Approach | Trade-offs | Verdict |
| --- | --- | --- |
| **A. Dart AST (`package:analyzer`) → Platform-Agnostic UI IR → iOS/Android Generators** | Fast, zero host-app compilation, deterministic, 100% unit-testable, supports variables/expressions/overrides cleanly. Requires maintaining widget-to-IR mappers for supported Flutter widgets. | **Selected** |
| **B. Compile & render host widget in Flutter test harness → rasterize to PNG** | Handles arbitrary Flutter widgets, but cannot run in isolation when host app has DI/Firebase/Flavors, loses native responsive `SafeArea`/text rendering, and slows CLI generation. | Rejected |
| **C. YAML-only declarative DSL (no Dart parsing)** | Simple to implement, but violates user requirement to auto-convert an existing Flutter `splash_page.dart`. | Rejected as primary; kept as Mode 2 fallback |

## 5. Architecture Overview

```
flutter_custom_native_splash.yaml
  ├── Mode 1: flutter_splash (.dart) ──▶ DartAstParser (package:analyzer)
  │                                        ├── Project Import Resolver (widgets, constants)
  │                                        ├── Variable & Expression Evaluator
  │                                        ├── Host Translation (.tr()) & Asset Collector
  └── Mode 2: simple YAML fields ──────▶ SimpleConfigBuilder
                                                │
                                                ▼
                                         SplashUiNode (IR Tree)
                                                │
                       ┌────────────────────────┴────────────────────────┐
                       ▼                                                 ▼
           IosSplashGenerator (if ios: true)               AndroidSplashGenerator (if android: true)
             ├── Assets.xcassets + bundle                    ├── res/drawable* (copied assets + shapes)
             ├── LaunchScreen.storyboard                     ├── activity_splash.xml / SplashActivity.kt
             ├── AppDelegate.swift (SplashViewController)    ├── MainActivity.kt (cached engine)
             └── Info.plist (SceneDelegate)                  └── AndroidManifest.xml (launcher swap)
```

## 6. Key Design Decisions (Calls Made)

1. **SVG handling on Android/iOS**: For `SvgPicture.asset(...)`, render/convert or bundle cleanly (using `flutter_svg` / SVG-to-VectorDrawable or rasterized `@1x/@2x/@3x` PNGs via CLI tool/pure-Dart fallback) so both iOS and Android render sharp icons without third-party native dependencies.
2. **Runner split in CI**: Keep Tier 1 (`ci.yaml`, `generate_code_coverate.yaml`) fast on `ubuntu-latest` with 100% line coverage. Run Tier 2 (`pixel_perfect_test.yaml`) on `macos-latest` (required for iOS Simulator; Android emulator can run on `macos-latest` or `ubuntu-latest` with KVM) on `workflow_dispatch` and release/tag/PR-to-publish.
3. **Backward compatibility**: Preserve `SplashConfig` and `SplashGenerator.generate(...)` Dart API alongside the new YAML-driven `dart run flutter_custom_native_splash:generate` entrypoint.

## 7. Open Questions for Builder

None blocking — ready for `writing-plans` once approved.
