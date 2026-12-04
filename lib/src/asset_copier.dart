import 'dart:io';

import 'package:path/path.dart' as p;

/// Result of copying splash assets to native iOS and Android resource folders.
class AssetMapping {
  const AssetMapping({
    required this.iosNames,
    required this.androidDrawables,
    required this.copiedFiles,
  });

  /// Maps Flutter asset path -> iOS `Assets.xcassets` image set name.
  final Map<String, String> iosNames;

  /// Maps Flutter asset path -> Android `@drawable/<name>` resource ref.
  final Map<String, String> androidDrawables;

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
    String androidSourceSet = 'main',
  }) {
    final iosNames = <String, String>{};
    final androidDrawables = <String, String>{};
    final copied = <String>[];
    final usedNames = <String>{};

    for (final relPath in assetPaths) {
      final srcFile = File(p.join(projectRoot, relPath));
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
        final destFile = File(p.join(xcassetsDir, '$resourceName$ext'));
        srcFile.copySync(destFile.path);
        final contentsFile = File(p.join(xcassetsDir, 'Contents.json'))
          ..writeAsStringSync('''
{
  "images" : [
    {
      "filename" : "$resourceName$ext",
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
                _svgToVectorDrawable(srcFile.readAsStringSync()));
          copied.add(xmlFile.path);
        } else {
          // Raster images go to drawable-nodpi so Android does not upscale
          // them from mdpi on the main thread before the splash can draw.
          final legacy = File(p.join(drawableDir, '$resourceName$ext'));
          if (legacy.existsSync()) legacy.deleteSync();
          final nodpiDir = Directory('$drawableDir-nodpi')
            ..createSync(recursive: true);
          final destFile = File(p.join(nodpiDir.path, '$resourceName$ext'));
          srcFile.copySync(destFile.path);
          copied.add(destFile.path);
        }
        androidDrawables[relPath] = '@drawable/$resourceName';
      }
    }

    return AssetMapping(
      iosNames: iosNames,
      androidDrawables: androidDrawables,
      copiedFiles: copied,
    );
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
      final fill = fillMatch?.group(1) ?? '#FF000000';
      paths.writeln(
        '    <path android:fillColor="$fill" '
        'android:pathData="${dMatch.group(1)}"/>',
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
