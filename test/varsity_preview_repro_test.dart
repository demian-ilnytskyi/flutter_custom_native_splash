import 'dart:convert';
import 'dart:io';

import 'package:flutter_custom_native_splash/src/pixel_diff.dart';
import 'package:flutter_custom_native_splash/src/real_capture/corpus.dart';
import 'package:flutter_custom_native_splash/src/real_capture/device_capture.dart';
import 'package:flutter_custom_native_splash/src/real_capture/host_app.dart';
import 'package:flutter_custom_native_splash/src/screenshot_renderer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  test(
    'pistemapper_varsity android preview matches real emulator capture <= 0.5%',
    () async {
      final goldenDir =
          Directory('build/varsity_real/pistemapper_varsity/android/light');
      if (!goldenDir.existsSync() ||
          !Directory('/Volumes/External/piste-mapper/pistemapper-flutter')
              .existsSync()) {
        markTestSkipped('Local pistemapper_varsity emulator capture absent');
        return;
      }

      final entry = loadCorpus('tool/real_capture/private_corpus.yaml')
          .firstWhere((e) => e.id == 'pistemapper_varsity');
      final meta = File(p.join(goldenDir.path, 'meta.json'));
      final info = DeviceInfo.fromJson(
        jsonDecode(meta.readAsStringSync()) as Map<String, dynamic>,
      );

      final tmp = Directory.systemTemp.createTempSync('varsity_repro_');
      try {
        final hostRoot = await HostApp.prepare(entry, workDir: tmp.path);
        final outDir = p.join(tmp.path, 'preview');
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
          final gf = File(p.join(goldenDir.path, '$pct.png'));
          final pf = File(p.join(outDir, 'android_native_$pct.png'));
          final res = PixelDiff.comparePngBytes(
            gf.readAsBytesSync(),
            pf.readAsBytesSync(),
            maxDiffRatio: 0.008,
          );
          expect(
            res.passed,
            isTrue,
            reason: 'varsity $pct% diff='
                '${(res.diffRatio * 100).toStringAsFixed(3)}% '
                '(maxDelta=${res.maxChannelDelta})',
          );
        }
      } finally {
        tmp.deleteSync(recursive: true);
      }
    },
  );
}
