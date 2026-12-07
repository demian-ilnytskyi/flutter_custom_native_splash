import 'dart:io';

import 'package:flutter_custom_native_splash/src/real_capture/device_capture.dart';
import 'package:flutter_custom_native_splash/src/screenshot_renderer.dart';
import 'package:path/path.dart' as p;

/// Renders Flutter / Android / iOS splash screenshots and pixel-compares them.
///
/// ```sh
/// dart run flutter_custom_native_splash:screenshots --out=screenshots
/// ```
///
/// Options: `--root=<project>`, `--out=<folder>` (default `screenshots`),
/// `--flavor=<name|all>`, `--width-px=<int>`, `--height-px=<int>`,
/// `--scale=<float>`, `--theme=light|dark`, `--status-bar=demo|none`.
Future<void> main(List<String> args) async {
  var root = Directory.current.path;
  var out = 'screenshots';
  String? flavor;
  int? widthPx;
  int? heightPx;
  double? scale;
  var theme = 'light';
  var statusBar = 'none';
  for (final arg in args) {
    if (arg.startsWith('--root=')) {
      root = arg.substring('--root='.length);
    } else if (arg.startsWith('--out=')) {
      out = arg.substring('--out='.length);
    } else if (arg.startsWith('--flavor=')) {
      flavor = arg.substring('--flavor='.length);
    } else if (arg.startsWith('--width-px=')) {
      widthPx = int.parse(arg.substring('--width-px='.length));
    } else if (arg.startsWith('--height-px=')) {
      heightPx = int.parse(arg.substring('--height-px='.length));
    } else if (arg.startsWith('--scale=')) {
      scale = double.parse(arg.substring('--scale='.length));
    } else if (arg.startsWith('--theme=')) {
      theme = arg.substring('--theme='.length);
    } else if (arg.startsWith('--status-bar=')) {
      statusBar = arg.substring('--status-bar='.length);
    }
  }
  final device = (widthPx != null && heightPx != null && scale != null)
      ? DeviceInfo(
          widthPx: widthPx,
          heightPx: heightPx,
          scale: scale,
          model: 'custom',
        )
      : null;
  exitCode = await ScreenshotRenderer.run(
    projectRoot: root,
    outputDir: p.isAbsolute(out) ? out : p.join(root, out),
    flavor: flavor,
    device: device,
    theme: theme,
    statusBar: statusBar,
  );
}
