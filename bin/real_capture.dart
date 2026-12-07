import 'dart:io';

import 'package:flutter_custom_native_splash/src/real_capture/device_capture.dart';

Future<void> main(List<String> args) async {
  final code = await runRealCaptureCli(args);
  if (code != 0) exit(code);
}
