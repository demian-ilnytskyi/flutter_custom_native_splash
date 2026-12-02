import 'package:flutter_custom_native_splash/src/android_generator.dart';
import 'package:flutter_custom_native_splash/src/config.dart';
import 'package:flutter_custom_native_splash/src/ios_generator.dart';

/// Result of running [SplashGenerator.generate].
class GenerationResult {
  const GenerationResult({
    required this.iosFiles,
    required this.androidFiles,
  });

  /// Generated iOS file paths.
  final List<String> iosFiles;

  /// Generated Android file paths.
  final List<String> androidFiles;

  /// Combined list of all generated iOS and Android file paths.
  List<String> get allFiles => [...iosFiles, ...androidFiles];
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
}
