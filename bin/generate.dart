import 'dart:io';

import 'package:flutter_custom_native_splash/generator.dart';
import 'package:path/path.dart' as p;

void main(List<String> args) {
  var root = Directory.current.path;
  var channel = const SplashConfig().channelName;
  var bg = const SplashConfig().backgroundColorHex;
  var includeIos = true;
  var includeAndroid = true;
  String? configPath;

  for (final arg in args) {
    if (arg.startsWith('--root=')) {
      root = arg.substring('--root='.length);
    } else if (arg.startsWith('--config=')) {
      configPath = arg.substring('--config='.length);
    } else if (arg.startsWith('--channel=')) {
      channel = arg.substring('--channel='.length);
    } else if (arg.startsWith('--bg=')) {
      bg = arg.substring('--bg='.length);
    } else if (arg == '--ios-only') {
      includeAndroid = false;
    } else if (arg == '--android-only') {
      includeIos = false;
    }
  }

  final defaultYaml = p.join(root, YamlSplashConfig.defaultFileName);
  final GenerationResult result;
  if (configPath != null || File(defaultYaml).existsSync()) {
    result = SplashGenerator.generateFromYaml(
      projectRoot: root,
      configPath: configPath,
    );
  } else {
    result = SplashGenerator.generate(
      projectRoot: root,
      config: SplashConfig(backgroundColorHex: bg, channelName: channel),
      includeIos: includeIos,
      includeAndroid: includeAndroid,
    );
  }

  stdout.writeln('Generated ${result.allFiles.length} files:');
  for (final file in result.allFiles) {
    stdout.writeln('  - $file');
  }
}
