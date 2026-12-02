import 'package:flutter_custom_native_splash/src/android_generator.dart';
import 'package:flutter_custom_native_splash/src/asset_copier.dart';
import 'package:flutter_custom_native_splash/src/config.dart';
import 'package:flutter_custom_native_splash/src/dart_splash_parser.dart';
import 'package:flutter_custom_native_splash/src/ios_generator.dart';
import 'package:flutter_custom_native_splash/src/splash_ir.dart';
import 'package:flutter_custom_native_splash/src/yaml_config.dart';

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
    final iosFiles = includeIos
        ? IosSplashGenerator.generate(projectRoot: projectRoot, config: config)
        : <String>[];
    final androidFiles = includeAndroid
        ? AndroidSplashGenerator.generate(
            projectRoot: projectRoot,
            config: config,
          )
        : <String>[];
    return GenerationResult(iosFiles: iosFiles, androidFiles: androidFiles);
  }

  /// Loads `flutter_custom_native_splash.yaml` from [projectRoot] and
  /// generates native iOS/Android splash screens and copied assets.
  static GenerationResult generateFromYaml({
    required String projectRoot,
    String? configPath,
  }) {
    final yaml = YamlSplashConfig.loadFromProject(
      projectRoot,
      configPath: configPath,
    );
    final config = yaml.toSplashConfig();
    if (yaml.flavors.isEmpty) {
      final ir = yaml.flutterSplashPath != null
          ? DartSplashParser.parseFile(
              projectRoot: projectRoot,
              filePath: yaml.flutterSplashPath!,
              flavor: yaml.flavor,
              percentParam: yaml.percentParam,
            )
          : SimpleConfigBuilder.build(yaml);

      return generateFromIr(
        projectRoot: projectRoot,
        ir: ir,
        config: config,
        includeIos: yaml.ios,
        includeAndroid: yaml.android,
      );
    }

    final primaryFlavor = yaml.flavor ??
        (yaml.flavors.containsKey('default')
            ? yaml.flavors['default']!
            : yaml.flavors.values.first);
    final primaryIr = yaml.flutterSplashPath != null
        ? DartSplashParser.parseFile(
            projectRoot: projectRoot,
            filePath: yaml.flutterSplashPath!,
            flavor: primaryFlavor,
            percentParam: yaml.percentParam,
          )
        : SimpleConfigBuilder.build(yaml);

    final baseAssets = AssetCopier.copyAssets(
      projectRoot: projectRoot,
      assetPaths: primaryIr.collectAssets(),
      includeIos: yaml.ios,
      includeAndroid: yaml.android,
    );

    final flavorIrs = <String, ({SplashScreenIr ir, AssetMapping assets})>{};
    final androidFiles = yaml.android
        ? AndroidSplashGenerator.generateFromIr(
            projectRoot: projectRoot,
            config: config,
            ir: primaryIr,
            assets: baseAssets,
          )
        : <String>[];
    final assetFiles = [...baseAssets.copiedFiles];

    for (final entry in yaml.flavors.entries) {
      final flavorIr = yaml.flutterSplashPath != null
          ? DartSplashParser.parseFile(
              projectRoot: projectRoot,
              filePath: yaml.flutterSplashPath!,
              flavor: entry.value,
              percentParam: yaml.percentParam,
            )
          : SimpleConfigBuilder.build(yaml);
      final flavorAssets = AssetCopier.copyAssets(
        projectRoot: projectRoot,
        assetPaths: flavorIr.collectAssets(),
        includeIos: yaml.ios,
        includeAndroid: yaml.android,
        androidSourceSet: entry.key,
      );
      assetFiles.addAll(flavorAssets.copiedFiles);
      flavorIrs[entry.key] = (ir: flavorIr, assets: flavorAssets);
      if (yaml.android) {
        androidFiles.addAll(
          AndroidSplashGenerator.generateFlavorResources(
            projectRoot: projectRoot,
            androidSourceSet: entry.key,
            config: config,
            ir: flavorIr,
            assets: flavorAssets,
          ),
        );
      }
    }

    final iosFiles = yaml.ios
        ? IosSplashGenerator.generateFromIr(
            projectRoot: projectRoot,
            config: config,
            ir: primaryIr,
            assets: baseAssets,
            flavorIrs: flavorIrs,
          )
        : <String>[];

    return GenerationResult(
      iosFiles: iosFiles,
      androidFiles: androidFiles,
      assetFiles: assetFiles,
    );
  }

  /// Generates native iOS/Android splash screens and assets from [ir].
  static GenerationResult generateFromIr({
    required String projectRoot,
    required SplashScreenIr ir,
    SplashConfig config = const SplashConfig(),
    bool includeIos = true,
    bool includeAndroid = true,
  }) {
    final assets = AssetCopier.copyAssets(
      projectRoot: projectRoot,
      assetPaths: ir.collectAssets(),
      includeIos: includeIos,
      includeAndroid: includeAndroid,
    );
    final iosFiles = includeIos
        ? IosSplashGenerator.generateFromIr(
            projectRoot: projectRoot,
            config: config,
            ir: ir,
            assets: assets,
          )
        : <String>[];
    final androidFiles = includeAndroid
        ? AndroidSplashGenerator.generateFromIr(
            projectRoot: projectRoot,
            config: config,
            ir: ir,
            assets: assets,
          )
        : <String>[];
    return GenerationResult(
      iosFiles: iosFiles,
      androidFiles: androidFiles,
      assetFiles: assets.copiedFiles,
    );
  }
}
