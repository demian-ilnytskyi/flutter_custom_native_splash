import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:flutter_custom_native_splash/src/real_capture/corpus.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

/// Copies and neutralizes a private `CorpusEntry` into a self-contained
/// neutral Flutter corpus project.
abstract final class Neutralizer {
  static const List<String> _words = [
    'alpha',
    'bravo',
    'charlie',
    'delta',
    'echo',
    'foxtrot',
    'golf',
    'hotel',
    'india',
    'juliet',
    'kilo',
    'lima',
    'mike',
    'november',
    'oscar',
    'papa',
    'quebec',
    'romeo',
    'sierra',
    'tango',
    'uniform',
    'victor',
    'whiskey',
    'xray',
    'yankee',
    'zulu',
    'amber',
    'birch',
    'cedar',
    'dune',
    'elm',
    'fern',
    'grove',
    'haven',
    'ivory',
    'jade',
    'linen',
    'maple',
    'north',
    'olive',
    'pearl',
    'quartz',
    'river',
    'slate',
    'topaz',
    'umber',
    'vale',
    'willow',
  ];

  static const List<List<int>> _palette = [
    [59, 130, 246],
    [16, 185, 129],
    [245, 158, 11],
    [99, 102, 241],
    [236, 72, 153],
    [20, 184, 166],
    [100, 116, 139],
    [139, 92, 246],
  ];

  static const List<String> _forbiddenTokens = [
    'pistemapper',
    'piste',
    'keepr',
    'fwipp',
    'beneficial',
    'planner',
    'pixelfield',
    'varsity',
    'tignes',
    'codinghouse',
    'sentry',
    'firebase',
    'supabase',
    'http://',
    'https://',
  ];

  /// Ensures `pubspec.yaml` and bundled OFL fonts exist at [corpusRoot].
  static void ensureCorpusProject(String corpusRoot) {
    final rootDir = Directory(corpusRoot)..createSync(recursive: true);
    final fontsDir = Directory(p.join(rootDir.path, 'fonts'))
      ..createSync(recursive: true);

    const fontFiles = [
      'Roboto-Regular.ttf',
      'Roboto-Medium.ttf',
      'Roboto-Bold.ttf',
      'RobotoMono-Regular.ttf',
      'RobotoMono-Bold.ttf',
      'RobotoCondensed-Regular.ttf',
      'RobotoCondensed-Bold.ttf',
    ];
    for (final name in fontFiles) {
      final src = File(p.join('tool/fonts', name));
      if (src.existsSync()) {
        src.copySync(p.join(fontsDir.path, name));
      }
    }

    File(p.join(rootDir.path, 'pubspec.yaml')).writeAsStringSync('''
name: neutral_corpus
description: Neutralized splash corpus for pixel-perfect verification.
publish_to: none
environment:
  sdk: ">=3.2.0 <4.0.0"
dependencies:
  flutter:
    sdk: flutter
flutter:
  uses-material-design: true
  fonts:
    - family: Roboto
      fonts:
        - asset: fonts/Roboto-Regular.ttf
          weight: 400
        - asset: fonts/Roboto-Medium.ttf
          weight: 500
        - asset: fonts/Roboto-Bold.ttf
          weight: 700
    - family: RobotoMono
      fonts:
        - asset: fonts/RobotoMono-Regular.ttf
          weight: 400
        - asset: fonts/RobotoMono-Bold.ttf
          weight: 700
    - family: RobotoCondensed
      fonts:
        - asset: fonts/RobotoCondensed-Regular.ttf
          weight: 400
        - asset: fonts/RobotoCondensed-Bold.ttf
          weight: 700
''');
  }

  /// Neutralizes [private] and writes it into [corpusRoot].
  static Future<CorpusEntry> neutralize(
    CorpusEntry private, {
    required String corpusRoot,
    Map<String, String>? sharedImports,
    Map<String, String>? sharedAssets,
    int maxImportDepth = 2,
  }) async {
    ensureCorpusProject(corpusRoot);

    final neutralId = neutralizeId(private.id);
    final appPrefix = neutralId.split('_').first;
    final packageName = _readPackageName(private.projectRoot);
    final pageRelDir = p.join('lib', 'pages', neutralId);
    final targetPageRel = p.join(pageRelDir, '$neutralId.dart');
    final targetPageAbs = p.join(corpusRoot, targetPageRel);

    final sourceFile = File(p.join(private.projectRoot, private.pagePath));
    final copiedImports = sharedImports ?? <String, String>{};
    final copiedAssets = sharedAssets ?? <String, String>{};

    _processDartFile(
      sourceFile: sourceFile,
      targetFile: File(targetPageAbs),
      privateRoot: private.projectRoot,
      corpusRoot: corpusRoot,
      neutralId: neutralId,
      appPrefix: appPrefix,
      packageName: packageName,
      depsRelDir: p.join('lib', 'shared', appPrefix),
      copiedImports: copiedImports,
      copiedAssets: copiedAssets,
      depth: 0,
      maxDepth: maxImportDepth,
    );

    return CorpusEntry(
      id: neutralId,
      projectRoot: corpusRoot,
      pagePath: targetPageRel.replaceAll(r'\', '/'),
      flavor:
          private.flavor == null ? null : _neutralizeFlavor(private.flavor!),
      themes: private.themes,
      yamlOverrides: private.yamlOverrides,
    );
  }

  /// Maps a private entry ID to a neutral `a1_..a5_` ID.
  static String neutralizeId(String id) {
    final mapped = id
        .replaceFirst(RegExp('^pistemapper_'), 'a1_')
        .replaceFirst(RegExp('^keepr_'), 'a2_')
        .replaceFirst(RegExp('^fwipp_'), 'a3_')
        .replaceFirst(RegExp('^beneficial_'), 'a4_')
        .replaceFirst(RegExp('^planner_'), 'a5_');
    return _scrubForbidden(mapped);
  }

  static String _neutralizeFlavor(String flavor) {
    return switch (flavor) {
      'tignes' => 'flavor_a',
      'varsity' => 'flavor_b',
      'lesarcs' => 'flavor_c',
      _ => _scrubForbidden(flavor),
    };
  }

  static String? _readPackageName(String projectRoot) {
    final pubspec = File(p.join(projectRoot, 'pubspec.yaml'));
    if (!pubspec.existsSync()) return null;
    final doc = loadYaml(pubspec.readAsStringSync());
    return doc is YamlMap ? doc['name']?.toString() : null;
  }

  static void _processDartFile({
    required File sourceFile,
    required File targetFile,
    required String privateRoot,
    required String corpusRoot,
    required String neutralId,
    required String appPrefix,
    required String? packageName,
    required String depsRelDir,
    required Map<String, String> copiedImports,
    required Map<String, String> copiedAssets,
    required int depth,
    required int maxDepth,
  }) {
    if (!sourceFile.existsSync()) return;
    final srcText = sourceFile.readAsStringSync();
    final parsed = parseString(
      content: srcText,
      path: sourceFile.path,
      throwIfDiagnostics: false,
    );

    final edits = <_TextEdit>[];

    // Rewrite local imports.
    for (final directive in parsed.unit.directives) {
      if (directive is UriBasedDirective) {
        final uriStr = directive.uri.stringValue;
        if (uriStr == null) continue;
        File? depFile;
        if (packageName != null && uriStr.startsWith('package:$packageName/')) {
          final rel = uriStr.substring('package:$packageName/'.length);
          depFile = File(p.join(privateRoot, 'lib', rel));
        } else if (!uriStr.contains(':')) {
          depFile =
              File(p.normalize(p.join(p.dirname(sourceFile.path), uriStr)));
        }

        if (depFile != null && depFile.existsSync() && depth < maxDepth) {
          final depAbs = p.normalize(depFile.path);
          var depTargetRel = copiedImports[depAbs];
          if (depTargetRel == null) {
            final idx = copiedImports.length + 1;
            depTargetRel = p.join(depsRelDir, 'dep_$idx.dart');
            copiedImports[depAbs] = depTargetRel;
            _processDartFile(
              sourceFile: depFile,
              targetFile: File(p.join(corpusRoot, depTargetRel)),
              privateRoot: privateRoot,
              corpusRoot: corpusRoot,
              neutralId: neutralId,
              appPrefix: appPrefix,
              packageName: packageName,
              depsRelDir: depsRelDir,
              copiedImports: copiedImports,
              copiedAssets: copiedAssets,
              depth: depth + 1,
              maxDepth: maxDepth,
            );
          }
          final relFromCurrent = p
              .relative(
                p.join(corpusRoot, depTargetRel),
                from: p.dirname(targetFile.path),
              )
              .replaceAll(r'\', '/');
          edits.add(
            _TextEdit(
              directive.uri.offset,
              directive.uri.end,
              "'$relFromCurrent'",
            ),
          );
        } else if ((depFile != null && depth >= maxDepth) ||
            _containsForbidden(uriStr)) {
          // Drop/replace deep or forbidden package imports with shared empty stub.
          final stubRel = p.join(depsRelDir, 'empty_stub.dart');
          final stubFile = File(p.join(corpusRoot, stubRel));
          if (!stubFile.existsSync()) {
            stubFile.parent.createSync(recursive: true);
            stubFile.writeAsStringSync('// Neutral stub\n');
          }
          final relFromCurrent = p
              .relative(
                stubFile.path,
                from: p.dirname(targetFile.path),
              )
              .replaceAll(r'\', '/');
          edits.add(
            _TextEdit(
              directive.uri.offset,
              directive.uri.end,
              "'$relFromCurrent'",
            ),
          );
        }
      }
    }

    // Rewrite string literals (assets + UI text).
    final collector = _LiteralCollector();
    parsed.unit.visitChildren(collector);

    for (final lit in collector.literals) {
      if (lit.parent is UriBasedDirective) continue;
      final value = lit.stringValue;
      if (value == null || value.isEmpty) continue;

      if (_looksLikeAsset(value, privateRoot)) {
        final neutralAsset = _neutralizeAsset(
          assetPath: value,
          privateRoot: privateRoot,
          corpusRoot: corpusRoot,
          neutralId: neutralId,
          copiedAssets: copiedAssets,
        );
        edits.add(_TextEdit(lit.offset, lit.end, "'$neutralAsset'"));
        continue;
      }

      // Skip interpolation-adjacent or single-char punctuation.
      if (value.trim().length <= 1) continue;
      final replacement = _neutralText(value);
      final escaped =
          replacement.replaceAll("'", r"\'").replaceAll(r'$', r'\$');
      edits.add(_TextEdit(lit.offset, lit.end, "'$escaped'"));
    }

    // Apply edits from back to front.
    edits.sort((a, b) => b.start.compareTo(a.start));
    var out = srcText;
    var lastStart = out.length + 1;
    for (final e in edits) {
      if (e.end > lastStart) continue;
      out = out.substring(0, e.start) + e.replacement + out.substring(e.end);
      lastStart = e.start;
    }

    // Scrub any remaining forbidden tokens (e.g. in comments or identifiers).
    out = _scrubForbidden(out);

    targetFile.parent.createSync(recursive: true);
    targetFile.writeAsStringSync(out);
  }

  static bool _looksLikeAsset(String value, String privateRoot) {
    final lower = value.toLowerCase();
    const exts = ['.png', '.jpg', '.jpeg', '.webp', '.svg', '.gif'];
    if (exts.any(lower.endsWith)) {
      return File(p.join(privateRoot, value)).existsSync() ||
          value.startsWith('assets/') ||
          value.startsWith('test/');
    }
    return false;
  }

  static String _neutralizeAsset({
    required String assetPath,
    required String privateRoot,
    required String corpusRoot,
    required String neutralId,
    required Map<String, String> copiedAssets,
  }) {
    final existing = copiedAssets[assetPath];
    if (existing != null) return existing;

    final srcFile = File(p.join(privateRoot, assetPath));
    final ext = p.extension(assetPath).toLowerCase();
    final idx = copiedAssets.length + 1;
    final outExt = ext == '.svg' ? '.svg' : '.png';
    final relOut = 'assets/${neutralId}_$idx$outExt';
    final outFile = File(p.join(corpusRoot, relOut))
      ..parent.createSync(recursive: true);

    final color = _palette[assetPath.hashCode.abs() % _palette.length];
    if (ext == '.svg') {
      var viewBox = '0 0 64 64';
      if (srcFile.existsSync()) {
        final svgText = srcFile.readAsStringSync();
        final vbMatch = RegExp('viewBox="([^"]+)"').firstMatch(svgText);
        if (vbMatch != null) {
          viewBox = vbMatch.group(1)!;
        }
      }
      final hex = '#'
          '${color[0].toRadixString(16).padLeft(2, '0')}'
          '${color[1].toRadixString(16).padLeft(2, '0')}'
          '${color[2].toRadixString(16).padLeft(2, '0')}';
      final vbParts = viewBox.split(RegExp(r'\s+'));
      final vw = double.tryParse(vbParts.length >= 4 ? vbParts[2] : '') ?? 64;
      final vh = double.tryParse(vbParts.length >= 4 ? vbParts[3] : '') ?? 64;
      final x0 = (vw * 0.1).toStringAsFixed(1);
      final y0 = (vh * 0.1).toStringAsFixed(1);
      final x1 = (vw * 0.9).toStringAsFixed(1);
      final y1 = (vh * 0.9).toStringAsFixed(1);
      outFile.writeAsStringSync(
        '<svg viewBox="$viewBox">'
        ' <path d="M $x0 $y0 H $x1 V $y1 H $x0 Z" fill="$hex"/>'
        ' </svg>\n',
      );
    } else {
      var width = 64;
      var height = 64;
      img.Image? decoded;
      if (srcFile.existsSync()) {
        decoded = img.decodeImage(srcFile.readAsBytesSync());
        if (decoded != null) {
          width = decoded.width;
          height = decoded.height;
        }
      }
      final outImg = img.Image(width: width, height: height, numChannels: 4);
      for (var y = 0; y < height; y++) {
        for (var x = 0; x < width; x++) {
          final a = decoded != null ? decoded.getPixel(x, y).a.toInt() : 255;
          outImg.setPixelRgba(x, y, color[0], color[1], color[2], a);
        }
      }
      outFile.writeAsBytesSync(img.encodePng(outImg));
    }

    copiedAssets[assetPath] = relOut;
    return relOut;
  }

  static String _neutralText(String original) {
    final len = original.length;
    if (len == 0) return '';
    final seed =
        original.codeUnits.fold<int>(17, (h, c) => (h * 31 + c) & 0x7fffffff);
    final buf = StringBuffer();
    var idx = seed % _words.length;
    while (buf.length < len) {
      if (buf.isNotEmpty) buf.write(' ');
      final w = _words[idx % _words.length];
      buf.write(buf.isEmpty ? '${w[0].toUpperCase()}${w.substring(1)}' : w);
      idx += 7;
    }
    return buf.toString().substring(0, len);
  }

  static bool _containsForbidden(String s) {
    final lower = s.toLowerCase();
    return _forbiddenTokens.any(lower.contains);
  }

  static String _scrubForbidden(String s) {
    var out = s;
    for (var i = 0; i < _forbiddenTokens.length; i++) {
      final token = _forbiddenTokens[i];
      final replacement = 'item${i + 1}';
      out = out.replaceAll(
        RegExp(RegExp.escape(token), caseSensitive: false),
        replacement,
      );
    }
    return out;
  }
}

class _TextEdit {
  const _TextEdit(this.start, this.end, this.replacement);
  final int start;
  final int end;
  final String replacement;
}

class _LiteralCollector extends RecursiveAstVisitor<void> {
  final List<SimpleStringLiteral> literals = [];

  @override
  void visitSimpleStringLiteral(SimpleStringLiteral node) {
    literals.add(node);
    super.visitSimpleStringLiteral(node);
  }
}
