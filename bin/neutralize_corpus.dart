import 'dart:io';

import 'package:flutter_custom_native_splash/src/real_capture/corpus.dart';
import 'package:flutter_custom_native_splash/src/real_capture/neutralizer.dart';
import 'package:path/path.dart' as p;

Future<void> main(List<String> args) async {
  var fromPath = 'tool/real_capture/private_corpus.yaml';
  var toRoot = 'test/corpus';
  var outManifest = 'tool/real_capture/corpus.yaml';

  for (final arg in args) {
    if (arg.startsWith('--from=')) {
      fromPath = arg.substring('--from='.length);
    } else if (arg.startsWith('--to=')) {
      toRoot = arg.substring('--to='.length);
    } else if (arg.startsWith('--out=')) {
      outManifest = arg.substring('--out='.length);
    }
  }

  final entries = loadCorpus(fromPath);
  final sharedImports = <String, String>{};
  final sharedAssets = <String, String>{};
  final buf = StringBuffer('entries:\n');
  for (final entry in entries) {
    final neutral = await Neutralizer.neutralize(
      entry,
      corpusRoot: toRoot,
      sharedImports: sharedImports,
      sharedAssets: sharedAssets,
    );
    buf
      ..writeln('  - id: ${neutral.id}')
      ..writeln('    project_root: ${neutral.projectRoot}')
      ..writeln('    page_path: ${neutral.pagePath}');
    if (neutral.flavor != null) {
      buf.writeln('    flavor: ${neutral.flavor}');
    }
    buf.writeln('    themes: [${neutral.themes.join(', ')}]');
    if (neutral.yamlOverrides.isNotEmpty) {
      buf.writeln('    yaml_overrides:');
      for (final ov in neutral.yamlOverrides.entries) {
        buf.writeln('      ${ov.key}: ${ov.value}');
      }
    }
  }

  File(outManifest)
    ..parent.createSync(recursive: true)
    ..writeAsStringSync(buf.toString());
  stdout.writeln(
    'Neutralized ${entries.length} entries -> '
    '${p.normalize(toRoot)} ($outManifest)',
  );
}
