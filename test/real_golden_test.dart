@Tags(['golden'])
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter_custom_native_splash/src/real_capture/compare_report.dart';
import 'package:flutter_custom_native_splash/src/real_capture/corpus.dart';
import 'package:flutter_custom_native_splash/src/real_capture/device_capture.dart';
import 'package:flutter_custom_native_splash/src/real_capture/host_app.dart';
import 'package:flutter_custom_native_splash/src/screenshot_renderer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  test('every committed golden matches simulated preview within 0.5%',
      () async {
    final goldensRoot = Directory('test/goldens/real');
    if (!goldensRoot.existsSync()) return;

    final entriesById = {
      for (final e in loadCorpus('tool/real_capture/corpus.yaml')) e.id: e,
    };

    final tmp = Directory.systemTemp.createTempSync('real_golden_check_');
    addTearDown(() => tmp.deleteSync(recursive: true));
    final previewDir = p.join('build', 'real_golden_report');
    Directory(previewDir).createSync(recursive: true);
    final hostWorkDir = p.join(tmp.path, 'host');

    final metas = goldensRoot
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => p.basename(f.path) == 'meta.json')
        .toList()
      ..sort((a, b) => a.path.compareTo(b.path));

    for (final metaFile in metas) {
      final themeDir = metaFile.parent;
      final rel = p.relative(themeDir.path, from: goldensRoot.path);
      final parts = p.split(rel);
      if (parts.length < 3) continue;
      final entryId = parts[0];
      final platform = parts[1];
      final theme = parts[2];
      final entry = entriesById[entryId];
      if (entry == null) continue;

      final info = DeviceInfo.fromJson(
        jsonDecode(metaFile.readAsStringSync()) as Map<String, dynamic>,
      );
      final percents = themeDir
          .listSync()
          .whereType<File>()
          .where((f) => p.extension(f.path) == '.png')
          .map((f) => int.tryParse(p.basenameWithoutExtension(f.path)))
          .whereType<int>()
          .toList()
        ..sort();
      if (percents.isEmpty) continue;

      final hostRoot = await HostApp.prepare(
        entry,
        workDir: hostWorkDir,
        reuseHost: true,
      );
      await ScreenshotRenderer.runNativePreview(
        projectRoot: hostRoot,
        outputDir: p.join(previewDir, entryId, platform, theme),
        platform: platform,
        flavor: entry.flavor ?? 'default',
        device: info,
        theme: theme,
        statusBar: 'demo',
        percents: percents,
      );
    }

    final summary = await compareAll(
      goldensDir: goldensRoot.path,
      previewDir: previewDir,
    );
    expect(
      summary.allPassed,
      isTrue,
      reason: 'See ${summary.reportPath} for failing rows',
    );
  });
}
