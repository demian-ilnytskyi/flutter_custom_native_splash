import 'dart:io';

import 'package:flutter_custom_native_splash/generator.dart';
import 'package:flutter_custom_native_splash/src/screenshot_renderer.dart';
import 'package:path/path.dart' as p;

Future<void> main(List<String> args) async {
  var root = Directory.current.path;
  var channel = const SplashConfig().channelName;
  var bg = const SplashConfig().backgroundColorHex;
  var includeIos = true;
  var includeAndroid = true;
  var remove = false;
  String? configPath;
  String? screenshots;

  for (final arg in args) {
    if (arg.startsWith('--root=')) {
      root = arg.substring('--root='.length);
    } else if (arg.startsWith('--config=')) {
      configPath = arg.substring('--config='.length);
    } else if (arg.startsWith('--channel=')) {
      channel = arg.substring('--channel='.length);
    } else if (arg.startsWith('--bg=')) {
      bg = arg.substring('--bg='.length);
    } else if (arg == '--screenshots') {
      screenshots = 'screenshots';
    } else if (arg.startsWith('--screenshots=')) {
      screenshots = arg.substring('--screenshots='.length);
    } else if (arg == '--ios-only') {
      includeAndroid = false;
    } else if (arg == '--android-only') {
      includeIos = false;
    } else if (arg == '--remove') {
      remove = true;
    }
  }

  if (remove) {
    final removed = SplashGenerator.remove(
      projectRoot: root,
      includeIos: includeIos,
      includeAndroid: includeAndroid,
    );
    stdout.writeln('Removed/reverted ${removed.allFiles.length} files:');
    for (final file in removed.allFiles) {
      stdout.writeln('  - $file');
    }
    return;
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

  final yamlFile = configPath ?? defaultYaml;
  if (screenshots == null && File(yamlFile).existsSync()) {
    screenshots = YamlSplashConfig.loadFromProject(
      root,
      configPath: configPath,
    ).screenshots;
  }
  if (screenshots != null) {
    exitCode = await ScreenshotRenderer.run(
      projectRoot: root,
      outputDir:
          p.isAbsolute(screenshots) ? screenshots : p.join(root, screenshots),
    );
  }
}
