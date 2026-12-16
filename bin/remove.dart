import 'dart:io';

import 'package:flutter_custom_native_splash/generator.dart';

void main(List<String> args) {
  var root = Directory.current.path;
  var includeIos = true;
  var includeAndroid = true;

  for (final arg in args) {
    if (arg.startsWith('--root=')) {
      root = arg.substring('--root='.length);
    } else if (arg == '--ios-only') {
      includeAndroid = false;
    } else if (arg == '--android-only') {
      includeIos = false;
    }
  }

  final result = SplashGenerator.remove(
    projectRoot: root,
    includeIos: includeIos,
    includeAndroid: includeAndroid,
  );

  stdout.writeln('Removed/reverted ${result.allFiles.length} files:');
  for (final file in result.allFiles) {
    stdout.writeln('  - $file');
  }
}
