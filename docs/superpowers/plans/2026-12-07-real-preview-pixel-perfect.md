# Pixel-Perfect Splash Previews (Real-Device Verified) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use
> superpowers:subagent-driven-development (recommended) or
> superpowers:executing-plans to implement this plan task-by-task. Steps use
> checkbox (`- [ ]`) syntax for tracking.

**Goal:** `dart run flutter_custom_native_splash:screenshots` keeps rendering
previews the fast simulated way (PIL for Android, preview app for iOS), but its
Android/iOS output must be pixel-identical to real screenshots of the generated
native splash on a real emulator/simulator, in light and dark theme, verified
against a corpus of at least 100 pages taken from 5 apps and saved into this
repo in neutral form. A GitHub workflow reruns the same real-vs-preview check
before every publish, and a failure blocks the publish.

**Architecture:** Add a real-capture harness that builds a tiny host app with
the generated native splash, freezes it at a given percent through a debug-only
launch flag, and screenshots it on the booted emulator/simulator. Real captures
are committed as goldens. A comparison step diffs the simulated preview against
each golden and writes heatmaps. Then the renderers get fixed until every corpus
entry passes. Dark mode is added end to end: parser → generator → renderers →
capture. The corpus pages are copied into `test/corpus/` with app branding
stripped (neutral design), so CI can run the full loop without the private apps.
A reusable workflow in `demian-ilnytskyi/workflows` runs it on an Android
emulator and an iOS simulator, and `package_publish.yml` gates publishing on it.

**Tech Stack:** GitHub Actions (`reactivecircus/android-emulator-runner`,
`macos-latest` simulators), Dart (package, CLI), Python 3 + Pillow
(`tool/render_android_preview.py`), bash + xcrun/ibtool/swiftc
(`tool/render_ios_preview.sh`), Kotlin/Swift (generated native code), `adb`,
`xcrun simctl`.

**Spec:** User request 2026-12-07 (this session): "it should still generate same
as now simple … make it like real screenshots, make real screenshots and check
their screenshots, if not same fix until it is pixel perfect … use any pages
from pistemapper, keepr, fwipp, beneficial (if app has light and dark theme it
should also support this), planner". Known real mismatches reported: pistemapper
`varsity` (text styles) and `tignes` (text style, background, icon color) differ
between the real native splash and Flutter. Do not fix those now; the preview
must show them honestly. Follow-up request: "save all these tests with a neutral
design for a GitHub workflow which does the same, run it every time before
publish; add a new param to my own workflow after the build step so it runs
before deploy, and if it fails do not deploy".

## Global Constraints

- Previews stay simulated (no device needed for `screenshots`). Real devices are
  needed only for `real_capture` (golden refresh).
- Do not change the generated native **visual** output to hide mismatches. Only
  the renderers get fixed. The exceptions are the debug freeze hook (Task 1) and
  dark mode (Tasks 6–7).
- Freeze hook only in debug builds: Android `BuildConfig.DEBUG`, iOS
  `#if DEBUG`. Release behavior unchanged.
- Pass criteria per frame: `PixelDiff` with channel tolerance 8, `maxDiffRatio`
  0.005 (0.5%), compared at the real device's pixel size.
- Status bar is deterministic in captures: Android demo mode (clock 0941, full
  battery, wifi 4); iOS
  `simctl status_bar override --time 9:41 --batteryLevel 100 --cellularBars 4`.
- Reference devices: committed goldens use the CI profiles below (create a local
  AVD `pixel_7` API 34 and an `iPhone 16 Pro` simulator to record them). Ad-hoc
  local runs may use any booted device (e.g. `emulator-5554`, `iPhone 18 Pro`).
  Each capture records `wm size`/`wm density` or the points size/scale in
  `meta.json`, and the previews render to match.
- Frames captured per entry/platform/theme: native at 0%, 25%, 50% (=
  `native_progress_max` for pistemapper) and the max value.
- Corpus apps (read-only, never commit to them):
  `/Volumes/External/piste-mapper/pistemapper-flutter`,
  `/Volumes/External/keepr-dating/keepr-dating-flutter`,
  `/Volumes/External/fwipp/fwipp`,
  `/Volumes/External/beneficial/beneficial_mobile`,
  `/Volumes/External/planner/planner-flutter`.
- Corpus size: minimum 100 distinct page files: pistemapper 30, keepr 20, fwipp
  20, beneficial 15, planner 15. pistemapper splash flavor variants (`default`,
  `tignes`, `varsity`, `lesarcs`) are extra and do not count toward the 100.
- Dark theme is captured only for apps that define one (planner `darkTheme()`,
  beneficial `AppColors.darkTheme`). The others are light only.
- Neutral corpus: nothing from the private apps may be committed as-is. In
  `test/corpus/` every string literal and translation key gets neutral text of
  the same length. Every image gets a generated placeholder with the same pixel
  size and alpha mask and a neutral flat/gradient fill. Fonts get OFL fonts
  bundled in the repo (Roboto, Inter, a serif and a mono). Colors are kept (not
  identifying). Identifiers, package names, URLs, DSNs and keys are removed.
- Forbidden tokens in `test/corpus/` and `test/goldens/`, case-insensitive:
  `pistemapper`, `piste`, `keepr`, `fwipp`, `beneficial`, `planner`,
  `pixelfield`, `varsity`, `tignes`, `codinghouse`, `sentry`, `firebase`,
  `supabase`, `http://`, `https://`.
- Committed goldens come from the neutral corpus, so CI can reproduce them. The
  original private pages are checked only locally
  (`--corpus=tool/real_capture/private_corpus.yaml`, gitignored).
- CI devices: Android emulator API 34, `pixel_7` profile, `x86_64`,
  `google_apis`, on `ubuntu-latest` with KVM. iOS: `iPhone 16 Pro` simulator on
  `macos-latest`. Goldens are recorded on these same profiles.
- Reusable workflow repo: `/Volumes/External/own_projects/workflows`
  (`demian-ilnytskyi/workflows`). Gate input name:
  `run_native_splash_pixel_check` (boolean, default `false`). Publishing must
  not run when the check fails.
- Manual runs: the whole check must be runnable by hand, both locally (one CLI
  command) and on GitHub (`workflow_dispatch` on every workflow involved), and
  both ways must be documented.
- Package keeps 100% line coverage on `lib/`.

## Review Focus

1. Custom fonts (pistemapper `IOS Font` SF Pro, LeagueSpartan): the preview must
   use the same font file and line metrics as the native text view. Text
   baseline drift is the most likely leftover diff.
2. `.sp/.h/.w/.r` ScreenUtil scaling at the real device size: the preview must
   scale with the captured device dimensions, not the hardcoded 402×874 /
   393×852.
3. Backdrop blur + translucent box over the background image (pistemapper card):
   the blur radius and color blending must match
   `RenderEffect`/`UIVisualEffectView` output.
4. A page that reads `Theme.of(context)` or an app color extension in dark mode,
   with no explicit dark color: it must fall back to the light value and not
   crash the parser.
5. Neutralization leaks or breaks a page: the forbidden-token test (Task 2b)
   must fail on any leak, and each neutral page must still parse to the same IR
   node structure as its original (same node types and sizes; only text, image
   pixels and fonts differ).
6. Corpus pages that use unsupported widgets: the parser renders them as
   `SizedBox`. Preview and native must still agree (both empty), and the report
   must list the unsupported widget names.

---

## File Structure

- `lib/src/android_ir_renderer.dart`, `lib/src/ios_ir_renderer.dart`: emit the
  debug freeze hook; emit dark variants (Task 7).
- `lib/src/real_capture/corpus.dart`: `CorpusEntry` model + YAML loader.
- `lib/src/real_capture/host_app.dart`: creates/refreshes the host app from the
  template and runs the generator against it.
- `lib/src/real_capture/device_capture.dart`: adb/simctl wrappers (theme, status
  bar, install, launch with percent, screenshot).
- `lib/src/real_capture/compare_report.dart`: diff of preview vs golden,
  heatmap, `report.md`.
- `bin/real_capture.dart`: CLI.
- `tool/real_capture/host_app/`: minimal Flutter app template whose `main()`
  never hides the splash.
- `tool/real_capture/private_corpus.yaml` (gitignored): manifest of the original
  private pages.
- `tool/real_capture/corpus.yaml`: committed manifest of the neutral pages in
  `test/corpus/`.
- `lib/src/real_capture/neutralizer.dart` + `bin/neutralize_corpus.dart`: copies
  a private page and its local imports into `test/corpus/`, neutralizing it.
- `test/corpus/` (a Flutter project: `pubspec.yaml`, `lib/pages/<id>.dart`,
  `assets/`, `fonts/`): the neutral corpus.
- `.github/workflows/real_preview_check.yaml` (package repo): calls the reusable
  workflow.
- `/Volumes/External/own_projects/workflows/.github/workflows/native_splash_pixel_check.yml`:
  reusable real-capture + compare workflow.
- `/Volumes/External/own_projects/workflows/.github/workflows/package_publish.yml`,
  `package_ci_build_and_test.yml`: new `run_native_splash_pixel_check` input.
- `test/goldens/real/<entry>/<platform>/<theme>/<pct>.png` + `meta.json`:
  committed real captures.
- `tool/render_android_preview.py`, `tool/render_ios_preview.sh`,
  `lib/src/screenshot_renderer.dart`: accept device size/density/theme args.
- `test/real_golden_test.dart`: offline regression, preview vs committed
  goldens.

---

### Task 1: Debug freeze hook in generated native splash

**Files:**

- Modify: `lib/src/android_ir_renderer.dart` (SplashActivity template:
  `onCreate`, `updateProgress`, `tryTransition`)
- Modify: `lib/src/ios_ir_renderer.dart` (SplashViewController template)
- Test: `test/native_first_frame_test.dart`

**Interfaces:**

- Produces: Android intent extra `splash_preview_percent: Int`. iOS launch
  argument `-splashPreviewPercent <int>`. When present in a debug build, the
  progress is pinned to `min(value, nativeProgressMax)`, the ticker/timeout is
  disabled, and the transition never happens.

- [ ] **Step 1: Write failing tests**:
      `test('android template pins progress when splash_preview_percent extra is set in debug')`
      asserts the generated Kotlin contains `BuildConfig.DEBUG` and
      `getIntExtra("splash_preview_percent", -1)`, and that `tryTransition`
      returns early when frozen.
      `test('ios template pins progress for -splashPreviewPercent under #if DEBUG')`
      asserts `#if DEBUG` and
      `UserDefaults.standard.object(forKey: "splashPreviewPercent")`.
- [ ] **Step 2: Run** `flutter test test/native_first_frame_test.dart`.
      Expected: FAIL.
- [ ] **Step 3: Implement** in both templates. Frozen state sets
      `targetProgress` and the bar/label at once, with no animation.
- [ ] **Step 4: Run** the tests. Expected: PASS. `flutter analyze lib test` is
      clean.
- [ ] **Step 5: Commit** `feat: debug-only splash preview freeze hook`

### Task 2: Corpus manifest + host app

**Files:**

- Create: `lib/src/real_capture/corpus.dart`,
  `lib/src/real_capture/host_app.dart`, `tool/real_capture/corpus.yaml`,
  `tool/real_capture/host_app/` (pubspec, `lib/main.dart`, android/ios from
  `flutter create`)
- Test: `test/real_capture_corpus_test.dart`

**Interfaces:**

- Produces:
  `class CorpusEntry { String id; String projectRoot; String pagePath; String? flavor; List<String> themes; Map<String,Object?> yamlOverrides; }`,
  `List<CorpusEntry> loadCorpus(String path)`,
  `Future<String> HostApp.prepare(CorpusEntry e, {required String workDir})`. It
  returns the host app root after running `SplashGenerator.generateFromYaml`
  with `flutter_splash` pointing at `<projectRoot>/<pagePath>`.

- [ ] **Step 1: Pick corpus pages**: at least 100 distinct page files (per-app
      counts in Global Constraints), chosen from the
      `*page*`/`*view*`/`*screen*` widget files under each app's `lib/`
      (available: pistemapper 195, keepr 55, fwipp 45, beneficial 38, planner
      47). Spread them for widget variety (text, images, svg, stack/positioned,
      rounded boxes, lists, forms, progress) and skip near-duplicates. Add
      pistemapper `lib/pages/splash_page/splash_page.dart` × flavors `default`,
      `tignes`, `varsity`, `lesarcs` on top of the 100. Write
      `tool/real_capture/private_corpus.yaml` (gitignored) with ids
      `<app>_<page_file_stem>` (flavor suffix for the splash variants). Add
      `themes: [light, dark]` only for planner and beneficial. Pages whose build
      needs constructor args use the defaults the parser already applies; list
      any page the parser can't evaluate in the report rather than dropping it
      silently.
- [ ] **Step 2: Write failing tests**: `loadCorpus` parses ids/themes/flavor.
      `test('committed corpus has >= 100 distinct pages with per-app minimums')`
      loads a manifest and asserts the distinct `(projectRoot, pagePath)` count
      is at least 100 and each app meets its minimum. A duplicate id throws
      `FormatException`. `HostApp.prepare` on the fixture page
      `test/fixtures/simple_splash.dart` creates `android/.../SplashActivity.kt`
      and `ios/Runner/AppDelegate.swift` in the work dir.
- [ ] **Step 3: Implement.** The parser needs the page's own project for
      assets/fonts/imports, so `prepare` parses with
      `projectRoot: e.projectRoot` and writes the generated output into the host
      app copy. Host `main.dart` calls only
      `WidgetsFlutterBinding.ensureInitialized()` and
      `runApp(const SizedBox())`, and never calls `hide`.
- [ ] **Step 4: Run** `flutter test test/real_capture_corpus_test.dart`.
      Expected: PASS.
- [ ] **Step 5: Commit** `feat: real-capture corpus and host app`

### Task 2b: Neutral corpus saved in the repo

**Files:**

- Create: `lib/src/real_capture/neutralizer.dart`, `bin/neutralize_corpus.dart`,
  `test/corpus/` (generated), `tool/real_capture/corpus.yaml` (generated),
  `tool/fonts/` (add OFL Inter, a serif and a mono next to the existing Roboto)
- Modify: `.gitignore` (`tool/real_capture/private_corpus.yaml`)
- Test: `test/neutral_corpus_test.dart`

**Interfaces:**

- Consumes: `CorpusEntry`, `loadCorpus` from Task 2.
- Produces:
  `Future<CorpusEntry> Neutralizer.neutralize(CorpusEntry private, {required String corpusRoot})`.
  It returns an entry with `projectRoot: test/corpus` and
  `pagePath: lib/pages/<id>.dart`. CLI:
  `dart run flutter_custom_native_splash:neutralize_corpus --from=tool/real_capture/private_corpus.yaml --to=test/corpus`.
  It writes `tool/real_capture/corpus.yaml` with the same ids, minus the app
  prefix replaced by `a1`..`a5`.

- [ ] **Step 1: Write failing tests**:
      `test('neutral corpus has no forbidden tokens')` scans every file in
      `test/corpus/`, `tool/real_capture/corpus.yaml` and `test/goldens/` for
      the Global Constraints token list.
      `test('neutral corpus meets the 100 page minimum')` runs the Task 2 count
      test against `tool/real_capture/corpus.yaml`.
      `test('neutral page keeps IR structure')` on the fixture
      `test/fixtures/simple_splash.dart` checks that the neutralized IR has the
      same node types/sizes in the same order, that the text differs, and that
      image dimensions are equal.
- [ ] **Step 2: Run** `flutter test test/neutral_corpus_test.dart`. Expected:
      FAIL.
- [ ] **Step 3: Implement.** Use `package:analyzer` to rewrite the page: string
      literals and `.tr()` keys become neutral words of equal length from a
      fixed seed (deterministic output), and local imports are inlined into
      `lib/pages/<id>/`. Images get a placeholder (same size, alpha kept, fill
      from a fixed neutral palette by hash). SVGs get the same viewBox with a
      neutral rect/circle per path's bbox. Fonts are mapped by weight to the
      bundled OFL fonts and declared in `test/corpus/pubspec.yaml`. Theme files
      used for dark mode are copied with names neutralized.
- [ ] **Step 4: Run** the neutralizer on the private corpus, then the tests.
      Expected: PASS. Spot-check 5 pages by generating native output for the
      private and neutral versions. Same layout, different content.
- [ ] **Step 5: Commit** `feat: neutral real-capture corpus (>=100 pages)`

### Task 3: Device capture + `real_capture` CLI

**Files:**

- Create: `lib/src/real_capture/device_capture.dart`, `bin/real_capture.dart`
- Modify: `pubspec.yaml` (`executables:` add `real_capture`)
- Test: `test/device_capture_test.dart` (command construction only, with an
  injected process runner)

**Interfaces:**

- Produces:
  `abstract class DeviceCapture { Future<DeviceInfo> info(); Future<void> setTheme(String theme); Future<void> freezeStatusBar(); Future<void> install(String hostRoot); Future<void> launch({required int percent}); Future<Uint8List> screenshot(); }`
  with `AndroidDeviceCapture(serial)` / `IosSimCapture(udid)`.
  `class DeviceInfo { int widthPx, heightPx; double scale; String model; }`.
- CLI:
  `dart run flutter_custom_native_splash:real_capture --corpus=tool/real_capture/corpus.yaml --out=test/goldens/real [--entry=<id>] [--platform=android|ios]`.
  It writes `<out>/<id>/<platform>/<theme>/<pct>.png` + `meta.json`
  (`DeviceInfo`, git sha of the corpus app, date).
- Manual check mode:
  `dart run flutter_custom_native_splash:real_capture --check [--entry=<id>] [--platform=android|ios] [--theme=light|dark] [--goldens=test/goldens/real]`.
  It captures into `build/real`, renders the previews, runs `compareAll`
  (Task 5) against the fresh captures and the committed goldens, prints the
  `report.md` path, and exits non-zero on any failed row. CI calls exactly this
  command.

- [ ] **Step 1: Write failing tests**:
      `test('--check exits 1 when a row fails and 0 when all pass')` with
      injected capture/compare fakes. `setTheme('dark')` on Android runs
      `adb -s emulator-5554 shell cmd uimode night yes`, and on iOS runs
      `xcrun simctl ui <udid> appearance dark`. `launch(percent: 25)` on Android
      runs
      `am start -W -n <pkg>/.SplashActivity --ei splash_preview_percent 25`, and
      on iOS runs
      `simctl launch --terminate-running-process <udid> <bundle> -splashPreviewPercent 25`.
      `screenshot` uses `adb exec-out screencap -p` /
      `simctl io <udid> screenshot -`.
- [ ] **Step 2: Run** the tests. Expected: FAIL.
- [ ] **Step 3: Implement.** Build with `flutter build apk --debug` /
      `flutter build ios --simulator --debug`. Wait for the first frame before
      the screenshot (poll until 2 consecutive screenshots are byte-identical,
      max 5s).
- [ ] **Step 4: Run** the tests (PASS), then run for real against the private
      corpus:
      `dart run flutter_custom_native_splash:real_capture --corpus=tool/real_capture/private_corpus.yaml --out=build/private_goldens --entry=pistemapper_tignes`.
      Expected: 4 PNGs per platform. Open them and confirm they show the tignes
      splash frozen at each percent. Private captures stay in `build/` and are
      never committed.
- [ ] **Step 5: Capture all neutral corpus entries**
      (`--corpus=tool/real_capture/corpus.yaml --out=test/goldens/real`; ≥100
      pages × 2 platforms × themes × 4 percents; run with `--entry` batches if
      the run is long) on the CI device profiles from Global Constraints. Commit
      the goldens. `feat: real device capture CLI + goldens`

### Task 4: Device-accurate preview renderers

**Files:**

- Modify: `tool/render_android_preview.py`, `tool/render_ios_preview.sh`,
  `lib/src/screenshot_renderer.dart`, `bin/screenshots.dart`
- Test: `test/pixel_perfect_test.dart`

**Interfaces:**

- Consumes: `meta.json` `DeviceInfo` from Task 3.
- Produces: renderer args
  `--width-px --height-px --scale --theme --status-bar=demo`.
  `ScreenshotRenderer.run(..., DeviceInfo? device, String theme = 'light')`. The
  preview draws the same demo status bar (9:41, full battery) as the golden.

- [ ] **Step 1: Write failing test**: rendering the `pistemapper_tignes` preview
      with the golden's `meta.json` gives a PNG of exactly the golden's pixel
      size.
- [ ] **Step 2: Run.** Expected: FAIL (hardcoded 393×852@2 / 402×874@3).
- [ ] **Step 3: Implement.** Remove the hardcoded `W, H, S` and safe-area
      constants. Derive the safe areas from the device model table (iOS) and the
      emulator insets (Android).
- [ ] **Step 4: Run.** Expected: PASS.
- [ ] **Step 5: Commit** `feat: previews render at real device geometry`

### Task 5: Compare report + fix loop until pixel perfect

**Files:**

- Create: `lib/src/real_capture/compare_report.dart`,
  `test/real_golden_test.dart`
- Modify: whatever renderer code the diffs point at
  (`tool/render_android_preview.py`, `tool/render_ios_preview.sh`,
  `lib/src/screenshot_renderer.dart`)

**Interfaces:**

- Produces:
  `Future<CompareSummary> compareAll({required String goldensDir, required String previewDir})`.
  It writes `<previewDir>/report.md` (table: entry, platform, theme, pct,
  diffRatio, pass) and `*_diff.png` heatmaps.

- [ ] **Step 1: Write the regression test** `test/real_golden_test.dart`: for
      every golden, render the preview with its `meta.json` and assert
      `PixelDiff.comparePngBytes(golden, preview, maxDiffRatio: 0.005).passed`.
      Tag it `golden` so it runs offline without a device.
- [ ] **Step 2: Run** `flutter test test/real_golden_test.dart`. Expected: FAIL.
      Save the first `report.md` as the baseline.
- [ ] **Step 3: Fix loop.** Take the worst entry from `report.md`, look at the
      heatmap, fix the renderer cause, and rerun. Append one line per fix to
      `docs/superpowers/plans/2026-12-07-real-preview-fixlog.md` (entry, cause,
      file). Expected causes to check first: font file/weight resolution, text
      baseline/line height, ScreenUtil scaling, blur radius, image
      scaling/cropping (`centerCrop` vs `aspectFill`), corner radius
      anti-aliasing, color space (sRGB vs P3 on iOS). pistemapper
      `tignes`/`varsity` must match the **real** native look (Global
      Constraints), not the Flutter one.
- [ ] **Step 4: Run** the full test until every row passes. Expected: PASS for
      all light entries. Then run the same comparison locally against the
      private corpus (`build/private_goldens`). It must also pass, which proves
      neutralization did not hide a renderer bug.
- [ ] **Step 5: Commit** per fixed cause: `fix(preview): <cause>`

### Task 6: Dark theme in the parser and config

**Files:**

- Modify: `lib/src/dart_splash_parser.dart`, `lib/src/yaml_config.dart`,
  `lib/src/splash_generator.dart`
- Test: `test/dart_splash_parser_test.dart`, `test/yaml_config_test.dart`

**Interfaces:**

- Produces: YAML key `dark: auto|true|false` (default `auto` = on when the page
  reads theme/brightness).
  `DartSplashParser.parseFile(..., Brightness brightness = Brightness.light)`.
  `YamlSplashConfig.darkMode`. The generator builds `irLight` and `irDark` when
  dark is enabled.

- [ ] **Step 1: Write failing tests**: the fixture
      `test/fixtures/themed_splash.dart` uses
      `Theme.of(context).brightness == Brightness.dark ? X : Y` and
      `MediaQuery.platformBrightnessOf(context)`. The parser returns color Y for
      light and X for dark. A themed color with no dark branch keeps the light
      value (Review Focus 4). Then add fixtures that mirror the theme access the
      corpus uses: planner `darkTheme()` ThemeData, and beneficial
      `AppColors.darkTheme` `CustomTheme`. Read both apps' theme files first and
      copy the access pattern exactly.
- [ ] **Step 2: Run.** Expected: FAIL.
- [ ] **Step 3: Implement** brightness in the parser scope. Resolve
      `Theme.of(context)` against the app's `theme`/`darkTheme` ThemeData found
      from `MaterialApp`.
- [ ] **Step 4: Run.** Expected: PASS, coverage 100%.
- [ ] **Step 5: Commit**
      `feat: parse splash pages for light and dark brightness`

### Task 7: Dark theme in generated native code, previews and captures

**Files:**

- Modify: `lib/src/android_ir_renderer.dart`, `lib/src/android_generator.dart`
  (`res/layout-night/activity_splash.xml`, `values-night`),
  `lib/src/ios_ir_renderer.dart`, `lib/src/ios_generator.dart` (build both view
  trees, pick by `traitCollection.userInterfaceStyle`; storyboard uses named
  colors with dark appearance in `Assets.xcassets`),
  `tool/render_android_preview.py` (read `layout-night` when `--theme=dark`),
  `tool/render_ios_preview.sh` (launch the preview app in dark appearance)
- Test: `test/native_first_frame_test.dart`, `test/real_golden_test.dart`

**Interfaces:**

- Consumes: `irDark` from Task 6, `--theme` from Task 4, `setTheme` from Task 3.

- [ ] **Step 1: Write failing tests**: generation with `dark: true` creates
      `res/layout-night/activity_splash.xml` with the dark colors. The iOS
      output contains `userInterfaceStyle == .dark` branching and colorsets with
      a `"appearances": [{"appearance":"luminosity","value":"dark"}]` entry.
- [ ] **Step 2: Run.** Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Recapture** the dark goldens for planner and beneficial
      (`real_capture --entry=<id>`). Run `test/real_golden_test.dart` and repeat
      the Task 5 fix loop for dark rows. Expected: all rows PASS.
- [ ] **Step 5: Commit** `feat: dark theme native splash + preview`

### Task 8: Docs and pistemapper refresh

**Files:**

- Modify: `README.md`, `llms.txt`

- [ ] **Step 1:** Add a README section "Verify previews against real devices":
      local manual run (`real_capture --check`, with
      `--entry/--platform/--theme` examples), golden refresh
      (`real_capture --out=test/goldens/real`), corpus refresh
      (`neutralize_corpus`), the GitHub manual run (Actions → "Real preview
      check" → Run workflow, with the inputs), how to read the
      `report.md`/heatmap artifact, and how a consumer project turns on
      `run_native_splash_pixel_check` in its publish workflow. Mirror it in
      `llms.txt`. Also document `real_capture` (requirements: a booted
      emulator/simulator; what it writes), the `dark` key, the freeze hook
      (debug only), and that previews are verified against real goldens.
- [ ] **Step 2:** In pistemapper, run
      `dart run flutter_custom_native_splash:screenshots --flavor=all`. Check
      that the tignes/varsity previews show the same mismatch the user saw on
      device.
- [ ] **Step 3:** Run `dart format --set-exit-if-changed lib test`,
      `flutter analyze lib test`, `flutter test --coverage`. Expected: clean,
      100% `lib/`.
- [ ] **Step 4: Commit** `docs: real-capture verification and dark mode`

### Task 9: Reusable `native_splash_pixel_check` workflow + publish gate

**Files:**

- Create:
  `/Volumes/External/own_projects/workflows/.github/workflows/native_splash_pixel_check.yml`
- Modify:
  `/Volumes/External/own_projects/workflows/.github/workflows/package_publish.yml`,
  `/Volumes/External/own_projects/workflows/.github/workflows/package_ci_build_and_test.yml`
- Modify (package repo): replace `.github/workflows/pixel_perfect_test.yaml`
  with `.github/workflows/real_preview_check.yaml`; add the publish workflow
  `.github/workflows/publish.yaml`

**Interfaces:**

- Produces: `workflow_call` inputs `working_directory` (default `.`), `corpus`
  (default `tool/real_capture/corpus.yaml`), `flutter_channel` (default
  `stable`), `android_api` (default `34`), `ios_device` (default
  `iPhone 16 Pro`), `entry` (default empty = all), `platform` (default `both`).
  It has two jobs: `android` (ubuntu-latest, KVM enabled,
  `reactivecircus/android-emulator-runner@v2` with `profile: pixel_7`,
  `arch: x86_64`, `target: google_apis`) and `ios` (macos-latest, boot
  `ios_device`). Each job: `flutter pub get` →
  `dart run flutter_custom_native_splash:real_capture --check` (the same manual
  command from Task 3) → upload `build/real`, previews, heatmaps and `report.md`
  as an artifact → exit non-zero on any failed row.
- `package_publish.yml` and `package_ci_build_and_test.yml` get the input
  `run_native_splash_pixel_check: boolean, default false`. In
  `package_publish.yml` add the input `project_type: string, default "nextjs"`
  (`flutter` publishes with `dart pub publish --force` through pub.dev OIDC, via
  `dart-lang/setup-dart`). The `publish` job gets
  `needs: [native-splash-pixel-check]` and
  `if: ${{ !cancelled() && (needs.native-splash-pixel-check.result == 'success' || needs.native-splash-pixel-check.result == 'skipped') }}`,
  so a failed check skips publishing. In `package_ci_build_and_test.yml` the
  check job runs after `build` (`needs: build`).

- [ ] **Step 1: Write the reusable workflow** with the inputs/jobs above.
      Validate it locally:
      `actionlint native_splash_pixel_check.yml package_publish.yml package_ci_build_and_test.yml`.
      Expected: no errors.
- [ ] **Step 2: Wire the gate** in `package_publish.yml` and
      `package_ci_build_and_test.yml`. Existing npm callers must keep working
      with defaults (`project_type: nextjs`, check off). Confirm with actionlint
      and by reading the job graph: with the input off, `publish` still runs.
- [ ] **Step 3: Package repo workflows.** `real_preview_check.yaml` runs on
      `workflow_dispatch` (inputs `entry`, `platform`, passed through) and on
      PRs touching `lib/**`, `tool/**`, `test/corpus/**`, `test/goldens/**` and
      calls `native_splash_pixel_check.yml@main`. `publish.yaml` runs on
      `push: tags: ['v*']` and `workflow_dispatch` and calls
      `package_publish.yml@main` with `project_type: flutter`,
      `run_native_splash_pixel_check: true`. Delete `pixel_perfect_test.yaml`.
- [ ] **Step 4: Prove the gate.** On a branch, break one renderer value on
      purpose (e.g. the text color offset) and push a PR: `real_preview_check`
      must fail with a heatmap artifact. Run `publish.yaml` with
      `workflow_dispatch` on that branch: `publish` must be skipped. Revert,
      rerun, and both pass. Paste both run URLs in the PR.
- [ ] **Step 5: Commit** in both repos:
      `feat: native splash pixel check gate before publish` (workflows repo
      first, since the package repo references `@main`).
