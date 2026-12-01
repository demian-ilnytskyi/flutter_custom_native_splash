import 'dart:io';

import 'package:flutter_custom_native_splash/generator.dart';

void main(List<String> args) {
  var root = Directory.current.path;
  var channel = const SplashConfig().channelName;
  var bg = const SplashConfig().backgroundColorHex;
  var includeIos = true;
  var includeAndroid = true;

  for (final arg in args) {
    if (arg.startsWith('--root=')) {
      root = arg.substring('--root='.length);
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

  final result = SplashGenerator.generate(
    projectRoot: root,
    config: SplashConfig(backgroundColorHex: bg, channelName: channel),
    includeIos: includeIos,
    includeAndroid: includeAndroid,
  );

  stdout.writeln('Generated ${result.allFiles.length} files:');
  for (final file in result.allFiles) {
    stdout.writeln('  - $file');
  }
}
