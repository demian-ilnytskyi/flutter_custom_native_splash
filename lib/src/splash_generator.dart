import 'package:flutter_custom_native_splash/src/android_generator.dart';
import 'package:flutter_custom_native_splash/src/config.dart';
import 'package:flutter_custom_native_splash/src/ios_generator.dart';

/// Result of running [SplashGenerator.generate].
class GenerationResult {
  const GenerationResult({
    required this.iosFiles,
    required this.androidFiles,
  });

  final List<String> iosFiles;
  final List<String> androidFiles;

  List<String> get allFiles => [...iosFiles, ...androidFiles];
}

/// Orchestrates generating both iOS and Android custom native splash screens.
class SplashGenerator {
  const SplashGenerator._();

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
