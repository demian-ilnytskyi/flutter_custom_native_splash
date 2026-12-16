# Project AI Rules (`flutter_custom_native_splash`)

## STRICT RULE: Reproduce on Emulator + Preview First Before Fixing Converter

1. **Capture real device/emulator first when layout/visual mismatch is reported:**
   - Set `debug_hold: native` in `flutter_custom_native_splash.yaml`, regenerate, run on emulator/device, and take a screenshot (`adb exec-out screencap -p`).
   - Set `debug_hold: off`, regenerate, run on emulator/device, and take a screenshot of the Flutter screen.
   - Compare real native vs real Flutter screenshots directly.
2. **Fix preview first:** Update `tool/render_android_preview.py` / `lib/src/screenshot_renderer.dart` if the preview doesn't reproduce what the real emulator shows.
3. **No blind converter edits:** Do **NOT** modify `dart_splash_parser.dart`, `android_ir_renderer.dart`, or `ios_ir_renderer.dart` before reproducing the mismatch in both the real emulator screenshot and the preview.
4. **Verify everywhere:** After fixing the converter, re-run `--screenshots`, re-capture on emulator, and run `flutter test test/screen_goldens_test.dart` (updating `test/screen_goldens/` baselines when intended).
