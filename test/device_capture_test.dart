import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_custom_native_splash/src/real_capture/device_capture.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

class _RecordedCall {
  const _RecordedCall(this.exe, this.args, {this.workingDirectory});
  final String exe;
  final List<String> args;
  final String? workingDirectory;

  String get joined => '$exe ${args.join(' ')}';
}

class _FakeRunner {
  final List<_RecordedCall> calls = [];
  Uint8List stdoutBytes = Uint8List.fromList([137, 80, 78, 71]);
  String stdoutStr = '';

  Future<ProcessResult> call(
    String exe,
    List<String> args, {
    String? workingDirectory,
    bool binaryStdout = false,
  }) async {
    calls.add(_RecordedCall(exe, args, workingDirectory: workingDirectory));
    return ProcessResult(
      0,
      0,
      binaryStdout ? stdoutBytes : stdoutStr,
      '',
    );
  }
}

class _FakeDeviceCapture implements DeviceCapture {
  @override
  Future<DeviceInfo> info() async => const DeviceInfo(
        widthPx: 1080,
        heightPx: 2400,
        scale: 2.625,
        model: 'pixel_7',
      );

  @override
  Future<void> setTheme(String theme) async {}

  @override
  Future<void> freezeStatusBar() async {}

  @override
  Future<void> install(String hostRoot) async {}

  @override
  Future<void> launch({required int percent}) async {}

  @override
  Future<Uint8List> screenshot() async => Uint8List.fromList([1, 2, 3, 4]);
}

void main() {
  test('AndroidDeviceCapture constructs expected adb commands', () async {
    final runner = _FakeRunner();
    final android = AndroidDeviceCapture(
      'emulator-5554',
      runner: runner.call,
    );

    await android.setTheme('dark');
    expect(
      runner.calls.last.joined,
      'adb -s emulator-5554 shell cmd uimode night yes',
    );

    await android.launch(percent: 25);
    expect(
      runner.calls.last.joined,
      'adb -s emulator-5554 shell am start -W -n '
      'com.example.splashhost.splash_host/.SplashActivity '
      '--ei splash_preview_percent 25',
    );

    final bytes = await android.screenshot();
    expect(
      runner.calls.last.joined,
      'adb -s emulator-5554 exec-out screencap -p',
    );
    expect(bytes, isNotEmpty);
  });

  test('IosSimCapture constructs expected simctl commands', () async {
    final runner = _FakeRunner();
    final ios = IosSimCapture(
      'UDID-123',
      runner: runner.call,
    );

    await ios.setTheme('dark');
    expect(
      runner.calls.last.joined,
      'xcrun simctl ui UDID-123 appearance dark',
    );

    await ios.launch(percent: 25);
    expect(
      runner.calls.last.joined,
      'xcrun simctl launch --terminate-running-process UDID-123 '
      'com.example.splashhost.splashHost -splashPreviewPercent 25',
    );

    final bytes = await ios.screenshot();
    expect(
      runner.calls.last.joined,
      startsWith('xcrun simctl io UDID-123 screenshot '),
    );
    expect(runner.calls.last.joined, endsWith('shot.png'));
    expect(bytes, isNotEmpty);
  });

  test('--check exits 1 when a row fails and 0 when all pass', () async {
    final tmp = Directory.systemTemp.createTempSync('real_capture_cli_');
    addTearDown(() => tmp.deleteSync(recursive: true));

    final corpusFile = File(p.join(tmp.path, 'corpus.yaml'))
      ..writeAsStringSync('''
entries:
  - id: simple
    project_root: .
    page_path: test/fixtures/simple_splash.dart
    themes: [light]
''');

    final failCode = await runRealCaptureCli(
      [
        '--check',
        '--corpus=${corpusFile.path}',
        '--platform=android',
        '--out=${p.join(tmp.path, 'out')}',
      ],
      deviceFactory: (_) async => _FakeDeviceCapture(),
      compareOverride: ({
        required String goldensDir,
        required String previewDir,
      }) async =>
          false,
    );
    expect(failCode, 1);

    final passCode = await runRealCaptureCli(
      [
        '--check',
        '--corpus=${corpusFile.path}',
        '--platform=android',
        '--out=${p.join(tmp.path, 'out2')}',
      ],
      deviceFactory: (_) async => _FakeDeviceCapture(),
      compareOverride: ({
        required String goldensDir,
        required String previewDir,
      }) async =>
          true,
    );
    expect(passCode, 0);

    // Verify meta.json was written.
    final meta = File(p.join(tmp.path, 'out2/simple/android/light/meta.json'));
    expect(meta.existsSync(), isTrue);
    final json = jsonDecode(meta.readAsStringSync()) as Map<String, dynamic>;
    expect(json['widthPx'], 1080);
  });
}
