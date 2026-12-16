import 'dart:io';

import 'package:flutter_custom_native_splash/src/font_embedder.dart';
import 'package:flutter_custom_native_splash/src/image_optimizer.dart';
import 'package:path/path.dart' as p;

/// Result of copying splash assets to native iOS and Android resource folders.
class AssetMapping {
  const AssetMapping({
    required this.iosNames,
    required this.androidDrawables,
    required this.copiedFiles,
    this.androidBlurDrawables = const {},
    this.iosBlurNames = const {},
    this.androidFonts = const {},
    this.iosFonts = const {},
  });

  /// Maps Flutter asset path -> iOS `Assets.xcassets` image set name.
  final Map<String, String> iosNames;

  /// Maps Flutter asset path -> Android `@drawable/<name>` resource ref.
  final Map<String, String> androidDrawables;

  /// Maps Flutter asset path -> Android blur placeholder `@drawable/<name>`.
  final Map<String, String> androidBlurDrawables;

  /// Maps Flutter asset path -> iOS blur placeholder image set name.
  final Map<String, String> iosBlurNames;

  /// Maps `family|weight` -> Android `@font/<name>` resource ref.
  final Map<String, String> androidFonts;

  /// Maps `family|weight` -> iOS data asset name holding the font file.
  final Map<String, String> iosFonts;

  /// All files written during asset copying.
  final List<String> copiedFiles;
}

/// Copies and converts Flutter splash assets (images, SVGs) to iOS & Android.
abstract final class AssetCopier {
  static String sanitizeAndroidName(String assetPath) {
    final base = p.basenameWithoutExtension(assetPath).toLowerCase();
    final cleaned = base.replaceAll(RegExp('[^a-z0-9_]+'), '_');
    final trimmed = cleaned.replaceAll(RegExp(r'^_+|_+$'), '');
    return 'splash_${trimmed.isEmpty ? 'asset' : trimmed}';
  }

  static AssetMapping copyAssets({
    required String projectRoot,
    required Set<String> assetPaths,
    required bool includeIos,
    required bool includeAndroid,
    String? sourceProjectRoot,
    String androidSourceSet = 'main',
    ImageOptimizerOptions imageOptimizer = const ImageOptimizerOptions(),
    Map<String, double?> assetWidths = const {},
    Map<String, Set<int>> fontUsage = const {},
  }) {
    final srcRoot = sourceProjectRoot ?? projectRoot;
    final iosNames = <String, String>{};
    final androidDrawables = <String, String>{};
    final androidBlur = <String, String>{};
    final iosBlur = <String, String>{};
    final copied = <String>[];
    final usedNames = <String>{};
    final androidFonts = <String, String>{};
    final iosFonts = <String, String>{};

    for (final relPath in assetPaths) {
      final srcFile = File(p.join(srcRoot, relPath));
      if (!srcFile.existsSync()) continue;

      var resourceName = sanitizeAndroidName(relPath);
      var suffix = 2;
      while (usedNames.contains(resourceName)) {
        resourceName = '${sanitizeAndroidName(relPath)}_$suffix';
        suffix++;
      }
      usedNames.add(resourceName);

      final ext = p.extension(relPath).toLowerCase();
      if (includeIos) {
        final xcassetsDir = p.join(
          projectRoot,
          'ios/Runner/Assets.xcassets',
          '$resourceName.imageset',
        );
        Directory(xcassetsDir).createSync(recursive: true);
        final iosOpt = ImageOptimizer.optimize(
          srcFile,
          imageOptimizer.forAsset(relPath),
          android: false,
          layoutWidth: assetWidths[relPath],
        );
        final iosExt = iosOpt?.extension ?? ext;
        for (final stale in Directory(xcassetsDir).listSync()) {
          if (stale is File && p.basename(stale.path) != 'Contents.json') {
            stale.deleteSync();
          }
        }
        final destFile = File(p.join(xcassetsDir, '$resourceName$iosExt'));
        if (iosOpt != null) {
          destFile.writeAsBytesSync(iosOpt.bytes);
        } else {
          srcFile.copySync(destFile.path);
        }
        final contentsFile = File(p.join(xcassetsDir, 'Contents.json'))
          ..writeAsStringSync('''
{
  "images" : [
    {
      "filename" : "$resourceName$iosExt",
      "idiom" : "universal"
    }
  ],
  "info" : {
    "author" : "xcode",
    "version" : 1
  }
}
''');
        iosNames[relPath] = resourceName;
        final blurOpt = imageOptimizer.forAsset(relPath);
        final iosBlurDir = Directory(
          p.join(
            projectRoot,
            'ios/Runner/Assets.xcassets',
            '${resourceName}_blur.imageset',
          ),
        );
        if (iosBlurDir.existsSync()) iosBlurDir.deleteSync(recursive: true);
        final iosBlurImg = ImageOptimizer.blurPlaceholder(
          srcFile,
          blurOpt,
          layoutWidth: assetWidths[relPath],
        );
        if (iosBlurImg != null) {
          iosBlurDir.createSync(recursive: true);
          final blurName = '${resourceName}_blur';
          final blurFile = File(
            p.join(iosBlurDir.path, '$blurName${iosBlurImg.extension}'),
          )..writeAsBytesSync(iosBlurImg.bytes);
          File(p.join(iosBlurDir.path, 'Contents.json')).writeAsStringSync(
            _catalogContents(
              'images',
              '$blurName${iosBlurImg.extension}',
            ),
          );
          iosBlur[relPath] = blurName;
          copied.add(blurFile.path);
        }
        copied.addAll([destFile.path, contentsFile.path]);
      }

      if (includeAndroid) {
        final drawableDir = p.join(
          projectRoot,
          'android/app/src/$androidSourceSet/res/drawable',
        );
        Directory(drawableDir).createSync(recursive: true);
        if (ext == '.svg') {
          final xmlFile = File(p.join(drawableDir, '$resourceName.xml'))
            ..writeAsStringSync(
                _svgToVectorDrawable(srcFile.readAsStringSync()),);
          copied.add(xmlFile.path);
        } else {
          // Raster images go to drawable-nodpi so Android does not upscale
          // them from mdpi on the main thread before the splash can draw.
          final legacy = File(p.join(drawableDir, '$resourceName$ext'));
          if (legacy.existsSync()) legacy.deleteSync();
          final nodpiDir = Directory('$drawableDir-nodpi')
            ..createSync(recursive: true);
          final androidOpt = ImageOptimizer.optimize(
            srcFile,
            imageOptimizer.forAsset(relPath),
            android: true,
            layoutWidth: assetWidths[relPath],
          );
          final androidExt = androidOpt?.extension ?? ext;
          for (final other in ['.png', '.jpg', '.jpeg', '.webp']) {
            final stale = File(p.join(nodpiDir.path, '$resourceName$other'));
            if (stale.existsSync()) stale.deleteSync();
          }
          final destFile =
              File(p.join(nodpiDir.path, '$resourceName$androidExt'));
          if (androidOpt != null) {
            destFile.writeAsBytesSync(androidOpt.bytes);
          } else {
            srcFile.copySync(destFile.path);
          }
          copied.add(destFile.path);
        }
        androidDrawables[relPath] = '@drawable/$resourceName';
        if (ext != '.svg') {
          final nodpi = Directory('$drawableDir-nodpi')
            ..createSync(recursive: true);
          for (final other in ['.png', '.jpg']) {
            final stale =
                File(p.join(nodpi.path, '${resourceName}_blur$other'));
            if (stale.existsSync()) stale.deleteSync();
          }
          final blurImg = ImageOptimizer.blurPlaceholder(
            srcFile,
            imageOptimizer.forAsset(relPath),
            layoutWidth: assetWidths[relPath],
          );
          if (blurImg != null) {
            final f = File(
              p.join(nodpi.path, '${resourceName}_blur${blurImg.extension}'),
            )..writeAsBytesSync(blurImg.bytes);
            androidBlur[relPath] = '@drawable/${resourceName}_blur';
            copied.add(f.path);
          }
        }
      }
    }

    _copyFonts(
      projectRoot: projectRoot,
      sourceProjectRoot: srcRoot,
      fontUsage: fontUsage,
      includeIos: includeIos,
      includeAndroid: includeAndroid,
      androidSourceSet: androidSourceSet,
      androidFonts: androidFonts,
      iosFonts: iosFonts,
      copied: copied,
    );

    return AssetMapping(
      iosNames: iosNames,
      androidDrawables: androidDrawables,
      copiedFiles: copied,
      androidBlurDrawables: androidBlur,
      iosBlurNames: iosBlur,
      androidFonts: androidFonts,
      iosFonts: iosFonts,
    );
  }

  static String _catalogContents(String key, String filename) =>
      '{\n  "$key" : [\n    {\n      "filename" : "$filename",\n'
      '      "idiom" : "universal"\n    }\n  ],\n'
      '  "info" : {\n    "author" : "xcode",\n    "version" : 1\n  }\n}\n';

  static void _copyFonts({
    required String projectRoot,
    required String sourceProjectRoot,
    required Map<String, Set<int>> fontUsage,
    required bool includeIos,
    required bool includeAndroid,
    required String androidSourceSet,
    required Map<String, String> androidFonts,
    required Map<String, String> iosFonts,
    required List<String> copied,
  }) {
    final byAndroid = <String, Set<int>>{};
    final byIos = <String, Set<int>>{};
    final androidOf = <String, String>{};
    final iosOf = <String, String>{};
    String? resolve(String family, int weight) {
      final asset =
          FontEmbedder.resolveAssetPath(sourceProjectRoot, family, weight);
      if (asset == null ||
          !File(p.join(sourceProjectRoot, asset)).existsSync()) {
        return null;
      }
      return asset;
    }

    for (final entry in fontUsage.entries) {
      final sep = entry.key.lastIndexOf('|');
      final family = entry.key.substring(0, sep);
      final weight = int.parse(entry.key.substring(sep + 1));
      final asset = resolve(family, weight);
      if (asset == null) continue;
      androidOf[entry.key] = asset;
      (byAndroid[asset] ??= <int>{}).addAll(entry.value);
      final iosAsset =
          (weight == 500 ? resolve(family, 400) : null) ?? asset;
      iosOf[entry.key] = iosAsset;
      (byIos[iosAsset] ??= <int>{}).addAll(entry.value);
    }
    for (final platform in [
      if (includeAndroid) (android: true, map: byAndroid),
      if (includeIos) (android: false, map: byIos),
    ]) {
      for (final entry in platform.map.entries) {
        final name = FontEmbedder.resourceName(entry.key);
        final ext = p.extension(entry.key).toLowerCase();
        final bytes = FontEmbedder.subsetBytes(
          File(p.join(sourceProjectRoot, entry.key)),
          entry.value,
        );
        if (platform.android) {
          final dir = Directory(
            p.join(projectRoot, 'android/app/src/$androidSourceSet/res/font'),
          )..createSync(recursive: true);
          final f = File(p.join(dir.path, '$name$ext'))
            ..writeAsBytesSync(bytes);
          copied.add(f.path);
        } else {
          final dir = Directory(
            p.join(projectRoot, 'ios/Runner/Assets.xcassets/$name.dataset'),
          )..createSync(recursive: true);
          final f = File(p.join(dir.path, '$name$ext'))
            ..writeAsBytesSync(bytes);
          final c = File(p.join(dir.path, 'Contents.json'))
            ..writeAsStringSync(_catalogContents('data', '$name$ext'));
          copied.addAll([f.path, c.path]);
        }
      }
    }
    for (final entry in androidOf.entries) {
      androidFonts[entry.key] =
          '@font/${FontEmbedder.resourceName(entry.value)}';
    }
    for (final entry in iosOf.entries) {
      iosFonts[entry.key] = FontEmbedder.resourceName(entry.value);
    }
  }

  static String _svgColor(String value) {
    final v = value.trim().toLowerCase();
    if (v == 'black') return '#FF000000';
    if (v == 'white') return '#FFFFFFFF';
    return value;
  }

  static String _svgToVectorDrawable(String svgContent) {
    final vbMatch = RegExp(
      r'''viewBox\s*=\s*["']\s*0\s+0\s+([0-9.]+)\s+([0-9.]+)\s*["']''',
    ).firstMatch(svgContent);
    final w = vbMatch?.group(1) ?? '24';
    final h = vbMatch?.group(2) ?? '24';

    final paths = StringBuffer();
    for (final m in RegExp(r'<path\b([^>]*)>', caseSensitive: false)
        .allMatches(svgContent)) {
      final attrs = m.group(1) ?? '';
      final dMatch =
          RegExp(r'''\bd\s*=\s*["']([^"']+)["']''').firstMatch(attrs);
      if (dMatch == null) continue;
      final fillMatch =
          RegExp(r'''\bfill\s*=\s*["']([^"']+)["']''').firstMatch(attrs);
      String? attr(String name) => RegExp(
            '(?:^|\\s)$name\\s*=\\s*' '''["']([^"']+)["']''',
          ).firstMatch(attrs)?.group(1);
      final stroke = attr('stroke');
      final rootNone = RegExp(
        r'''<svg[^>]*\sfill\s*=\s*["']none''',
      ).hasMatch(svgContent);
      final fill = fillMatch?.group(1) ??
          (stroke != null || rootNone ? 'none' : '#FF000000');
      final fillAttr = fill == 'none' ? '' : 'android:fillColor="$fill" ';
      final strokeAttr = stroke == null || stroke == 'none'
          ? ''
          : 'android:strokeColor="${_svgColor(stroke)}" '
              'android:strokeWidth="${attr('stroke-width') ?? '1'}" '
              'android:strokeLineCap="${attr('stroke-linecap') ?? 'butt'}" '
              'android:strokeLineJoin="${attr('stroke-linejoin') ?? 'miter'}" ';
      paths.writeln(
        '    <path $fillAttr$strokeAttr'
        'android:pathData="${dMatch.group(1)}"/>',
      );
    }
    if (paths.isEmpty) {
      paths.writeln(
        '    <path android:fillColor="#FF000000" '
        'android:pathData="M0,0 L$w,0 L$w,$h L0,$h Z"/>',
      );
    }

    return '''
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="${w}dp"
    android:height="${h}dp"
    android:viewportWidth="$w"
    android:viewportHeight="$h">
$paths</vector>
''';
  }
}
