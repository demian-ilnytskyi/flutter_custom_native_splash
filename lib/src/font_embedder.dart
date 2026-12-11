import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

/// Resolves project fonts declared in `pubspec.yaml` and subsets them to the
/// glyphs a splash actually uses.
abstract final class FontEmbedder {
  static String? resolveAssetPath(
    String projectRoot,
    String family,
    int weight,
  ) {
    final pubspec = File(p.join(projectRoot, 'pubspec.yaml'));
    if (!pubspec.existsSync()) return null;
    final doc = loadYaml(pubspec.readAsStringSync());
    final fonts = (doc is YamlMap ? doc['flutter'] : null) is YamlMap
        ? ((doc as YamlMap)['flutter'] as YamlMap)['fonts']
        : null;
    if (fonts is! YamlList) return null;
    for (final entry in fonts) {
      if (entry is! YamlMap || entry['family'] != family) continue;
      final faces = entry['fonts'];
      if (faces is! YamlList) return null;
      String? best;
      var bestDiff = 1 << 30;
      for (final face in faces) {
        if (face is! YamlMap || face['asset'] is! String) continue;
        final w = (face['weight'] as int?) ?? 400;
        final diff = (w - weight).abs();
        if (diff < bestDiff) {
          bestDiff = diff;
          best = face['asset'] as String;
        }
      }
      return best;
    }
    return null;
  }

  static String resourceName(String assetPath) {
    final base = p.basenameWithoutExtension(assetPath).toLowerCase();
    final cleaned = base
        .replaceAll(RegExp('[^a-z0-9_]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
    return 'splash_font_${cleaned.isEmpty ? 'face' : cleaned}';
  }

  static bool? _subsetAvailable;

  static bool get _hasSubsetter => _subsetAvailable ??= _probe();

  static bool _probe() {
    try {
      return Process.runSync('pyftsubset', ['--help']).exitCode == 0;
    } on ProcessException {
      return false;
    }
  }

  /// Returns font bytes limited to [runes] when `pyftsubset` is available,
  /// otherwise the full font file.
  static List<int> subsetBytes(File font, Set<int> runes) {
    if (_hasSubsetter) {
      final tmp = Directory.systemTemp.createTempSync('splash_font_');
      try {
        final out = p.join(tmp.path, 'out${p.extension(font.path)}');
        final unicodes =
            (runes.toList()..sort()).map((r) => r.toRadixString(16)).join(',');
        final res = Process.runSync('pyftsubset', [
          font.path,
          '--unicodes=$unicodes,20,a0',
          '--layout-features=*',
          '--name-IDs=*',
          '--output-file=$out',
        ]);
        if (res.exitCode == 0 && File(out).existsSync()) {
          return File(out).readAsBytesSync();
        }
      } finally {
        tmp.deleteSync(recursive: true);
      }
    }
    stderr.writeln(
      'Warning: pyftsubset (fonttools) not found; embedding full font '
      '${p.basename(font.path)}.',
    );
    return font.readAsBytesSync();
  }
}
