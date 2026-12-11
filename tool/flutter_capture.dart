import 'dart:io';

import 'package:flutter_custom_native_splash/src/real_capture/device_capture.dart';

Future<void> main(List<String> args) async {
  final apk = args[0];
  final pkg = args[1];
  final out = args[2];
  const serial = 'emulator-5554';
  final cap = AndroidDeviceCapture(serial, packageName: pkg);
  await cap.setTheme('light');
  await cap.freezeStatusBar();
  await Process.run('adb', ['-s', serial, 'install', '-r', apk]);
  await Process.run('adb', ['-s', serial, 'shell', 'am', 'force-stop', pkg]);
  await Process.run('adb', [
    '-s',
    serial,
    'shell',
    'monkey',
    '-p',
    pkg,
    '-c',
    'android.intent.category.LAUNCHER',
    '1',
  ]);
  await Future<void>.delayed(const Duration(seconds: 8));
  File(out)
    ..createSync(recursive: true)
    ..writeAsBytesSync(await cap.screenshot());
}
