import 'dart:io';

import 'package:flutter_custom_native_splash/src/android_generator.dart';
import 'package:flutter_custom_native_splash/src/asset_copier.dart';
import 'package:flutter_custom_native_splash/src/dart_splash_parser.dart';
import 'package:flutter_custom_native_splash/src/ios_generator.dart';
import 'package:flutter_custom_native_splash/src/real_capture/corpus.dart';
import 'package:flutter_custom_native_splash/src/yaml_config.dart';
import 'package:path/path.dart' as p;

/// Prepares a runnable Flutter host app with a corpus entry's generated
/// native splash screen.
abstract final class HostApp {
  /// Default path to the minimal host app template.
  static const String defaultTemplateDir = 'tool/real_capture/host_app';

  /// Copies [templateDir] into `<workDir>/<entry.id>` and generates native
  /// splash files for [entry] inside it. Returns the prepared host app root.
  static Future<String> prepare(
    CorpusEntry entry, {
    required String workDir,
    String templateDir = defaultTemplateDir,
  }) async {
    final hostRoot = p.join(workDir, entry.id);
    final hostDir = Directory(hostRoot);
    if (hostDir.existsSync()) {
      hostDir.deleteSync(recursive: true);
    }
    _copyDirectory(Directory(templateDir), hostDir);

    final percentParam =
        entry.yamlOverrides['percent_param']?.toString() ?? 'percent';
    final ir = DartSplashParser.parseFile(
      projectRoot: entry.projectRoot,
      filePath: entry.pagePath,
      flavor: entry.flavor,
      percentParam: percentParam,
    );

    final baseYaml = YamlSplashConfig(
      flutterSplashPath: entry.pagePath,
      flavor: entry.flavor,
      percentParam: percentParam,
      nativeProgressMax:
          (entry.yamlOverrides['native_progress_max'] as int?) ?? 100,
      minDurationMs:
          (entry.yamlOverrides['min_duration_ms'] as int?) ?? 0,
      maxTimeoutMs:
          (entry.yamlOverrides['max_timeout_ms'] as int?) ?? 8000,
    );
    final config = baseYaml.toSplashConfig();

    final assets = AssetCopier.copyAssets(
      projectRoot: hostRoot,
      sourceProjectRoot: entry.projectRoot,
      assetPaths: ir.collectAssets(),
      assetWidths: ir.collectAssetWidths(),
      fontUsage: ir.collectFontUsage(),
      includeIos: true,
      includeAndroid: true,
      imageOptimizer: baseYaml.imageOptimizer,
    );

    IosSplashGenerator.generateFromIr(
      projectRoot: hostRoot,
      config: config,
      ir: ir,
      assets: assets,
    );
    AndroidSplashGenerator.generateFromIr(
      projectRoot: hostRoot,
      config: config,
      ir: ir,
      assets: assets,
    );

    return hostRoot;
  }

  static void _copyDirectory(Directory src, Directory dst) {
    dst.createSync(recursive: true);
    for (final entity in src.listSync(followLinks: false)) {
      final name = p.basename(entity.path);
      if (name == '.dart_tool' || name == 'build') continue;
      final targetPath = p.join(dst.path, name);
      if (entity is Directory) {
        _copyDirectory(entity, Directory(targetPath));
      } else if (entity is File) {
        entity.copySync(targetPath);
      }
    }
  }
}
