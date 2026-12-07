import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_custom_native_splash/src/pixel_diff.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;

/// Result of comparing a single golden frame against its simulated preview.
class CompareRow {
  const CompareRow({
    required this.entry,
    required this.platform,
    required this.theme,
    required this.pct,
    required this.diffRatio,
    required this.passed,
    this.diffPath,
  });

  final String entry;
  final String platform;
  final String theme;
  final int pct;
  final double diffRatio;
  final bool passed;
  final String? diffPath;
}

/// Summary of comparing all golden frames against simulated previews.
class CompareSummary {
  const CompareSummary({
    required this.rows,
    required this.reportPath,
  });

  final List<CompareRow> rows;
  final String reportPath;

  bool get allPassed => rows.every((r) => r.passed);
}

/// Compares every golden PNG under [goldensDir] against matching previews in
/// [previewDir], writes `*_diff.png` heatmaps for mismatches, and generates
/// `<previewDir>/report.md`.
Future<CompareSummary> compareAll({
  required String goldensDir,
  required String previewDir,
  double maxDiffRatio = 0.005,
  int channelTolerance = PixelDiff.defaultChannelTolerance,
}) async {
  final goldensRoot = Directory(goldensDir);
  final outRoot = Directory(previewDir)..createSync(recursive: true);
  final rows = <CompareRow>[];

  if (goldensRoot.existsSync()) {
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
      final entry = parts[0];
      final platform = parts[1];
      final theme = parts[2];

      final pngs = themeDir
          .listSync()
          .whereType<File>()
          .where((f) => p.extension(f.path) == '.png')
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));

      for (final gFile in pngs) {
        final stem = p.basenameWithoutExtension(gFile.path);
        final pct = int.tryParse(stem);
        if (pct == null) continue;

        final previewName = '${platform}_native_$pct.png';
        final pFile =
            File(p.join(previewDir, entry, platform, theme, previewName));
        if (!pFile.existsSync()) {
          rows.add(
            CompareRow(
              entry: entry,
              platform: platform,
              theme: theme,
              pct: pct,
              diffRatio: 1,
              passed: false,
            ),
          );
          continue;
        }

        final gBytes = gFile.readAsBytesSync();
        final pBytes = pFile.readAsBytesSync();
        final diff = PixelDiff.comparePngBytes(
          gBytes,
          pBytes,
          maxDiffRatio: maxDiffRatio,
          channelTolerance: channelTolerance,
        );

        String? diffPath;
        if (!diff.passed) {
          diffPath = p.join(
            previewDir,
            entry,
            platform,
            theme,
            '${pct}_diff.png',
          );
          _writeHeatmap(gBytes, pBytes, diffPath, channelTolerance);
        }

        rows.add(
          CompareRow(
            entry: entry,
            platform: platform,
            theme: theme,
            pct: pct,
            diffRatio: diff.diffRatio,
            passed: diff.passed,
            diffPath: diffPath,
          ),
        );
      }
    }
  }

  final reportPath = p.join(outRoot.path, 'report.md');
  final buf = StringBuffer()
    ..writeln('# Real vs Preview Pixel Report')
    ..writeln()
    ..writeln('| Entry | Platform | Theme | Pct | Diff Ratio | Pass |')
    ..writeln('|---|---|---|---:|---:|:---:|');
  final sorted = [...rows]
    ..sort((a, b) => b.diffRatio.compareTo(a.diffRatio));
  for (final r in sorted) {
    final pctStr = '${(r.diffRatio * 100).toStringAsFixed(3)}%';
    buf.writeln(
      '| ${r.entry} | ${r.platform} | ${r.theme} | ${r.pct}% | $pctStr | '
      '${r.passed ? 'PASS' : 'FAIL'} |',
    );
  }
  File(reportPath).writeAsStringSync(buf.toString());
  return CompareSummary(rows: rows, reportPath: reportPath);
}

void _writeHeatmap(
  Uint8List goldenBytes,
  Uint8List previewBytes,
  String outPath,
  int tolerance,
) {
  final g = img.decodePng(goldenBytes);
  final pRaw = img.decodePng(previewBytes);
  if (g == null || pRaw == null) return;
  final pr = (pRaw.width == g.width && pRaw.height == g.height)
      ? pRaw
      : img.copyResize(pRaw, width: g.width, height: g.height);
  final out = img.Image(width: g.width, height: g.height);
  for (var y = 0; y < g.height; y++) {
    for (var x = 0; x < g.width; x++) {
      final p1 = g.getPixel(x, y);
      final p2 = pr.getPixel(x, y);
      final delta = math.max(
        (p1.r.toInt() - p2.r.toInt()).abs(),
        math.max(
          (p1.g.toInt() - p2.g.toInt()).abs(),
          (p1.b.toInt() - p2.b.toInt()).abs(),
        ),
      );
      if (delta > tolerance) {
        out.setPixelRgba(x, y, 255, 0, 0, 255);
      } else {
        out.setPixelRgba(
          x,
          y,
          (p1.r.toInt() * 0.35).round(),
          (p1.g.toInt() * 0.35).round(),
          (p1.b.toInt() * 0.35).round(),
          255,
        );
      }
    }
  }
  File(outPath)
    ..parent.createSync(recursive: true)
    ..writeAsBytesSync(img.encodePng(out));
}
