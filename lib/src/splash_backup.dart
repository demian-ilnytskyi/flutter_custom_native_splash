import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

/// Snapshots pre-existing native files before splash generation so
/// `SplashGenerator.remove` can restore the exact original state.
class SplashBackup {
  static const String _backupSubdir =
      '.dart_tool/flutter_custom_native_splash/backup';
  static const String _manifestName = 'manifest.json';

  static String backupDirPath(String projectRoot) =>
      p.join(projectRoot, _backupSubdir);

  static bool hasBackup(String projectRoot) =>
      File(p.join(backupDirPath(projectRoot), _manifestName)).existsSync();

  /// Captures pre-existing files that `SplashGenerator` may modify or replace,
  /// and returns a callback to record newly created files after generation.
  static void Function(Iterable<String> generatedFiles) prepare(
    String projectRoot,
  ) {
    final backupDir = backupDirPath(projectRoot);
    final manifestFile = File(p.join(backupDir, _manifestName));
    final existedBefore = <String>{};

    final Set<String> backedUp;
    final Set<String> created;

    if (manifestFile.existsSync()) {
      final data =
          jsonDecode(manifestFile.readAsStringSync()) as Map<String, dynamic>;
      backedUp = Set<String>.from(
        (data['backedUp'] as List<dynamic>? ?? const []).cast<String>(),
      );
      created = Set<String>.from(
        (data['created'] as List<dynamic>? ?? const []).cast<String>(),
      );
    } else {
      backedUp = <String>{};
      created = <String>{};
      for (final rel in _candidateNativeFiles(projectRoot)) {
        final file = File(p.join(projectRoot, rel));
        if (!file.existsSync()) continue;
        existedBefore.add(rel);
        final dest = File(p.join(backupDir, 'files', rel));
        dest.parent.createSync(recursive: true);
        file.copySync(dest.path);
        backedUp.add(rel);
      }
    }

    return (Iterable<String> generatedFiles) {
      for (final rawPath in generatedFiles) {
        final rel = _toRelative(projectRoot, rawPath);
        if (rel == null) continue;
        if (!backedUp.contains(rel) && !existedBefore.contains(rel)) {
          created.add(rel);
        }
      }
      manifestFile.parent.createSync(recursive: true);
      manifestFile.writeAsStringSync(
        const JsonEncoder.withIndent('  ').convert({
          'backedUp': backedUp.toList()..sort(),
          'created': created.toList()..sort(),
        }),
      );
    };
  }

  /// Restores backed-up files, deletes created files, and clears the backup.
  static List<String> restore(String projectRoot) {
    final backupDir = backupDirPath(projectRoot);
    final manifestFile = File(p.join(backupDir, _manifestName));
    if (!manifestFile.existsSync()) return const [];

    final data =
        jsonDecode(manifestFile.readAsStringSync()) as Map<String, dynamic>;
    final backedUp =
        (data['backedUp'] as List<dynamic>? ?? const []).cast<String>();
    final created =
        (data['created'] as List<dynamic>? ?? const []).cast<String>();

    final affected = <String>[];

    for (final rel in created) {
      final target = File(p.join(projectRoot, rel));
      if (target.existsSync()) {
        target.deleteSync();
        affected.add(target.path);
        _pruneEmptyAssetOrResDir(projectRoot, target.parent);
      }
    }

    for (final rel in backedUp) {
      final src = File(p.join(backupDir, 'files', rel));
      if (!src.existsSync()) continue;
      final dest = File(p.join(projectRoot, rel));
      dest.parent.createSync(recursive: true);
      src.copySync(dest.path);
      affected.add(dest.path);
    }

    final dir = Directory(backupDir);
    if (dir.existsSync()) {
      dir.deleteSync(recursive: true);
    }
    return affected;
  }

  static List<String> _candidateNativeFiles(String projectRoot) {
    final candidates = <String>[
      'android/app/src/main/AndroidManifest.xml',
      'ios/Runner/AppDelegate.swift',
      'ios/Runner/Info.plist',
      'ios/Runner/Base.lproj/LaunchScreen.storyboard',
    ];

    for (final lang in ['kotlin', 'java']) {
      final langDir = Directory(
        p.join(projectRoot, 'android/app/src/main/$lang'),
      );
      if (langDir.existsSync()) {
        for (final entity in langDir.listSync(recursive: true)) {
          if (entity is File && entity.path.endsWith('MainActivity.kt')) {
            final rel = _toRelative(projectRoot, entity.path);
            if (rel != null) candidates.add(rel);
          }
        }
      }
    }

    final launchImgSet = Directory(
      p.join(projectRoot, 'ios/Runner/Assets.xcassets/LaunchImage.imageset'),
    );
    if (launchImgSet.existsSync()) {
      for (final entity in launchImgSet.listSync(recursive: true)) {
        if (entity is File) {
          final rel = _toRelative(projectRoot, entity.path);
          if (rel != null) candidates.add(rel);
        }
      }
    }

    return candidates;
  }

  static String? _toRelative(String projectRoot, String filePath) {
    final normRoot = p.normalize(p.absolute(projectRoot));
    final normFile = p.normalize(p.absolute(filePath));
    if (!p.isWithin(normRoot, normFile)) return null;
    return p.relative(normFile, from: normRoot).replaceAll(r'\', '/');
  }

  static void _pruneEmptyAssetOrResDir(String projectRoot, Directory dir) {
    final normRoot = p.normalize(p.absolute(projectRoot));
    var current = dir;
    while (p.isWithin(normRoot, current.path)) {
      final name = p.basename(current.path);
      final isPrunable = name.startsWith('layout') ||
          name.startsWith('drawable') ||
          name.startsWith('values') ||
          name == 'raw' ||
          (name.startsWith('splash_') &&
              (name.endsWith('.imageset') || name.endsWith('.colorset')));
      if (!isPrunable || !current.existsSync()) break;
      if (current.listSync().isNotEmpty) break;
      current.deleteSync();
      current = current.parent;
    }
  }
}
