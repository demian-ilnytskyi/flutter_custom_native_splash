import 'dart:convert';
import 'dart:io';

import 'package:flutter_custom_native_splash/src/pixel_diff.dart';
import 'package:flutter_custom_native_splash/src/real_capture/corpus.dart';
import 'package:flutter_custom_native_splash/src/real_capture/device_capture.dart';
import 'package:flutter_custom_native_splash/src/real_capture/host_app.dart';
import 'package:flutter_custom_native_splash/src/screenshot_renderer.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;

Future<void> main(List<String> args) async {
  const goldenDir = 'build/varsity_real/pistemapper_varsity/android/light';
  final outDir = args.isNotEmpty ? args.first : 'build/varsity_repro';
  final entry = loadCorpus('tool/real_capture/private_corpus.yaml')
      .firstWhere((e) => e.id == 'pistemapper_varsity');
  final info = DeviceInfo.fromJson(
    jsonDecode(File(p.join(goldenDir, 'meta.json')).readAsStringSync())
        as Map<String, dynamic>,
  );
  final tmp = Directory.systemTemp.createTempSync('varsity_repro_');
  try {
    final hostRoot = await HostApp.prepare(entry, workDir: tmp.path);
    Directory(outDir).createSync(recursive: true);
    await ScreenshotRenderer.runNativePreview(
      projectRoot: hostRoot,
      outputDir: outDir,
      platform: 'android',
      flavor: entry.flavor ?? 'default',
      device: info,
      statusBar: 'demo',
      percents: const [0, 25, 50],
    );
    for (final pct in const [0, 25, 50]) {
      final gb = File(p.join(goldenDir, '$pct.png')).readAsBytesSync();
      final pb =
          File(p.join(outDir, 'android_native_$pct.png')).readAsBytesSync();
      final res = PixelDiff.comparePngBytes(gb, pb, maxDiffRatio: 0.008);
      stdout.writeln(
        '$pct%: ${(res.diffRatio * 100).toStringAsFixed(3)}% '
        'maxDelta=${res.maxChannelDelta}',
      );
      final g = img.decodePng(gb)!;
      final a = img.decodePng(pb)!;
      final d = img.Image(width: g.width, height: g.height);
      for (var y = 0; y < g.height; y++) {
        for (var x = 0; x < g.width; x++) {
          final gp = g.getPixel(x, y);
          final ap = a.getPixel(x, y);
          final delta = [
            (gp.r - ap.r).abs(),
            (gp.g - ap.g).abs(),
            (gp.b - ap.b).abs(),
          ].reduce((m, v) => v > m ? v : m);
          if (delta > PixelDiff.defaultChannelTolerance) {
            d.setPixelRgb(x, y, 255, 0, 0);
          } else {
            d.setPixelRgb(
              x,
              y,
              (gp.r * 0.3 + 178).round(),
              (gp.g * 0.3 + 178).round(),
              (gp.b * 0.3 + 178).round(),
            );
          }
        }
      }
      File(p.join(outDir, 'diff_$pct.png')).writeAsBytesSync(img.encodePng(d));
    }
  } finally {
    for (final f in tmp.listSync(recursive: true)) {
      if (f is File && f.path.endsWith('activity_splash.xml')) {
        f.copySync('build/varsity_repro/activity_splash.xml');
      }
    }
    tmp.deleteSync(recursive: true);
  }
}
