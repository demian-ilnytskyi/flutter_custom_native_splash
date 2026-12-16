import 'dart:io';

import 'package:flutter_custom_native_splash/src/android_generator.dart';
import 'package:flutter_custom_native_splash/src/asset_copier.dart';
import 'package:flutter_custom_native_splash/src/config.dart';
import 'package:flutter_custom_native_splash/src/dart_splash_parser.dart';
import 'package:flutter_custom_native_splash/src/image_optimizer.dart';
import 'package:flutter_custom_native_splash/src/ios_generator.dart';
import 'package:flutter_custom_native_splash/src/splash_backup.dart';
import 'package:flutter_custom_native_splash/src/splash_ir.dart';
import 'package:flutter_custom_native_splash/src/yaml_config.dart';
import 'package:path/path.dart' as p;

/// Result of running [SplashGenerator.generate] or
/// [SplashGenerator.generateFromYaml].
class GenerationResult {
  const GenerationResult({
    required this.iosFiles,
    required this.androidFiles,
    this.assetFiles = const [],
  });

  /// Generated iOS file paths.
  final List<String> iosFiles;

  /// Generated Android file paths.
  final List<String> androidFiles;

  /// Copied or converted asset file paths.
  final List<String> assetFiles;

  /// Combined list of all generated iOS, Android, and asset file paths.
  List<String> get allFiles => [...iosFiles, ...androidFiles, ...assetFiles];
}

/// Orchestrates generating both iOS and Android custom native splash screens.
abstract final class SplashGenerator {
  /// Generates native splash files under [projectRoot] using [config].
  static GenerationResult generate({
    required String projectRoot,
    SplashConfig config = const SplashConfig(),
    bool includeIos = true,
    bool includeAndroid = true,
  }) {
    final recordBackup = SplashBackup.prepare(projectRoot);
    final iosFiles = includeIos
        ? IosSplashGenerator.generate(projectRoot: projectRoot, config: config)
        : <String>[];
    final androidFiles = includeAndroid
        ? AndroidSplashGenerator.generate(
            projectRoot: projectRoot,
            config: config,
          )
        : <String>[];
    final result = GenerationResult(
      iosFiles: iosFiles,
      androidFiles: androidFiles,
    );
    recordBackup(result.allFiles);
    return result;
  }

  /// Loads `flutter_custom_native_splash.yaml` from [projectRoot] and
  /// generates native iOS/Android splash screens and copied assets.
  static GenerationResult generateFromYaml({
    required String projectRoot,
    String? configPath,
  }) {
    final recordBackup = SplashBackup.prepare(projectRoot);
    final defaultCfgFile = File(
      p.join(projectRoot, YamlSplashConfig.defaultFileName),
    );
    final hasBaseYaml = configPath != null || defaultCfgFile.existsSync();
    final earlyFlavorFiles = !hasBaseYaml
        ? YamlSplashConfig.discoverFlavorFiles(projectRoot)
        : const <String, YamlSplashConfig>{};
    final baseYaml = hasBaseYaml || earlyFlavorFiles.isEmpty
        ? YamlSplashConfig.loadFromProject(
            projectRoot,
            configPath: configPath,
          )
        : const YamlSplashConfig();

    final flavorFiles = configPath == null
        ? YamlSplashConfig.discoverFlavorFiles(
            projectRoot,
            baseConfig: hasBaseYaml ? baseYaml : null,
          )
        : const <String, YamlSplashConfig>{};
    final resolvedFlavors = <String, YamlSplashConfig>{
      ...baseYaml.flavorConfigs,
      ...flavorFiles,
    };

    if (resolvedFlavors.isEmpty) {
      final ir = _buildIr(projectRoot, baseYaml);
      final darkIr = _buildDarkIrIfEnabled(projectRoot, baseYaml);
      return generateFromIr(
        projectRoot: projectRoot,
        ir: ir,
        darkIr: darkIr,
        config: baseYaml.toSplashConfig(),
        includeIos: baseYaml.ios,
        includeAndroid: baseYaml.android,
        imageOptimizer: baseYaml.imageOptimizer,
      );
    }

    final primaryKey = resolvedFlavors.containsKey('default')
        ? 'default'
        : resolvedFlavors.keys.first;
    final primaryCfg = resolvedFlavors[primaryKey]!;
    final primaryIr = _buildIr(projectRoot, primaryCfg);
    final allFontUsage = <String, Set<int>>{};
    for (final cfg in resolvedFlavors.values) {
      for (final e in _buildIr(projectRoot, cfg).collectFontUsage().entries) {
        (allFontUsage[e.key] ??= <int>{}).addAll(e.value);
      }
    }
    final baseAssets = AssetCopier.copyAssets(
      projectRoot: projectRoot,
      assetPaths: primaryIr.collectAssets(),
      assetWidths: primaryIr.collectAssetWidths(),
      fontUsage: allFontUsage,
      includeIos: primaryCfg.ios,
      includeAndroid: primaryCfg.android,
      imageOptimizer: primaryCfg.imageOptimizer,
    );

    final flavorIrs = <String, ({SplashScreenIr ir, AssetMapping assets})>{};
    final androidFiles = primaryCfg.android
        ? AndroidSplashGenerator.generateFromIr(
            projectRoot: projectRoot,
            config: primaryCfg.toSplashConfig(),
            ir: primaryIr,
            assets: baseAssets,
          )
        : <String>[];
    final assetFiles = [...baseAssets.copiedFiles];

    for (final entry in resolvedFlavors.entries) {
      final fCfg = entry.value;
      final flavorIr = _buildIr(projectRoot, fCfg);
      final flavorAssets = AssetCopier.copyAssets(
        projectRoot: projectRoot,
        assetPaths: flavorIr.collectAssets(),
        assetWidths: flavorIr.collectAssetWidths(),
        fontUsage: allFontUsage,
        includeIos: fCfg.ios,
        includeAndroid: fCfg.android,
        androidSourceSet: entry.key,
        imageOptimizer: fCfg.imageOptimizer,
      );
      assetFiles.addAll(flavorAssets.copiedFiles);
      if (fCfg.ios) {
        flavorIrs[entry.key] = (ir: flavorIr, assets: flavorAssets);
      }
      if (fCfg.android) {
        androidFiles.addAll(
          AndroidSplashGenerator.generateFlavorResources(
            projectRoot: projectRoot,
            androidSourceSet: entry.key,
            config: fCfg.toSplashConfig(),
            ir: flavorIr,
            assets: flavorAssets,
          ),
        );
      }
    }

    final iosFiles = flavorIrs.isNotEmpty
        ? IosSplashGenerator.generateFromIr(
            projectRoot: projectRoot,
            config: primaryCfg.toSplashConfig(),
            ir: primaryIr,
            assets: baseAssets,
            flavorIrs: flavorIrs,
          )
        : <String>[];

    final result = GenerationResult(
      iosFiles: iosFiles,
      androidFiles: androidFiles,
      assetFiles: assetFiles,
    );
    recordBackup(result.allFiles);
    return result;
  }

  static SplashScreenIr _buildIr(
    String projectRoot,
    YamlSplashConfig yaml, {
    Brightness brightness = Brightness.light,
  }) =>
      yaml.flutterSplashPath != null
          ? DartSplashParser.parseFile(
              projectRoot: projectRoot,
              filePath: yaml.flutterSplashPath!,
              flavor: yaml.flavor,
              percentParam: yaml.percentParam,
              brightness: brightness,
            )
          : SimpleConfigBuilder.build(yaml);

  static SplashScreenIr? _buildDarkIrIfEnabled(
    String projectRoot,
    YamlSplashConfig yaml,
  ) {
    final splashPath = yaml.flutterSplashPath == null
        ? null
        : DartSplashParser.splitEntry(yaml.flutterSplashPath!).path;
    if (yaml.darkMode == 'false' || splashPath == null) {
      return null;
    }
    if (yaml.darkMode == 'true') {
      return _buildIr(projectRoot, yaml, brightness: Brightness.dark);
    }
    // 'auto': enable when the splash page references theme or brightness.
    final abs =
        p.isAbsolute(splashPath) ? splashPath : p.join(projectRoot, splashPath);
    final file = File(abs);
    if (!file.existsSync()) return null;
    final src = file.readAsStringSync();
    if (src.contains('Theme.of') ||
        src.contains('Brightness') ||
        src.contains('darkTheme')) {
      return _buildIr(projectRoot, yaml, brightness: Brightness.dark);
    }
    return null;
  }

  /// Generates native iOS/Android splash screens and assets from [ir].
  static GenerationResult generateFromIr({
    required String projectRoot,
    required SplashScreenIr ir,
    SplashScreenIr? darkIr,
    SplashConfig config = const SplashConfig(),
    bool includeIos = true,
    bool includeAndroid = true,
    ImageOptimizerOptions imageOptimizer = const ImageOptimizerOptions(),
  }) {
    final assets = AssetCopier.copyAssets(
      projectRoot: projectRoot,
      assetPaths: {
        ...ir.collectAssets(),
        if (darkIr != null) ...darkIr.collectAssets(),
      },
      assetWidths: ir.collectAssetWidths(),
      fontUsage: ir.collectFontUsage(),
      includeIos: includeIos,
      includeAndroid: includeAndroid,
      imageOptimizer: imageOptimizer,
    );
    final iosFiles = includeIos
        ? IosSplashGenerator.generateFromIr(
            projectRoot: projectRoot,
            config: config,
            ir: ir,
            darkIr: darkIr,
            assets: assets,
          )
        : <String>[];
    final androidFiles = includeAndroid
        ? AndroidSplashGenerator.generateFromIr(
            projectRoot: projectRoot,
            config: config,
            ir: ir,
            darkIr: darkIr,
            assets: assets,
          )
        : <String>[];
    return GenerationResult(
      iosFiles: iosFiles,
      androidFiles: androidFiles,
      assetFiles: assets.copiedFiles,
    );
  }

  /// Removes generated iOS and Android splash files and reverts modified
  /// native entry points (`AndroidManifest.xml`, `AppDelegate.swift`, etc.).
  static GenerationResult remove({
    required String projectRoot,
    bool includeIos = true,
    bool includeAndroid = true,
  }) {
    if (SplashBackup.hasBackup(projectRoot)) {
      final restored = SplashBackup.restore(projectRoot);
      final iosFiles = restored
          .where((f) => f.replaceAll(r'\', '/').contains('/ios/'))
          .toList();
      final androidFiles = restored
          .where((f) => f.replaceAll(r'\', '/').contains('/android/'))
          .toList();
      return GenerationResult(
        iosFiles: iosFiles,
        androidFiles: androidFiles,
      );
    }
    final iosFiles = includeIos
        ? IosSplashGenerator.remove(projectRoot)
        : <String>[];
    final androidFiles = includeAndroid
        ? AndroidSplashGenerator.remove(projectRoot)
        : <String>[];
    return GenerationResult(
      iosFiles: iosFiles,
      androidFiles: androidFiles,
    );
  }
}
