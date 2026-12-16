import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_custom_native_splash/generator.dart';
import 'package:flutter_custom_native_splash/src/screenshot_renderer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;

void main() {
  final rootDir = Directory(p.join('test', 'screen_goldens'));
  final screens = rootDir.existsSync()
      ? (rootDir.listSync().whereType<Directory>().toList()
        ..sort((a, b) => a.path.compareTo(b.path)))
      : <Directory>[];

  for (final screenDir in screens) {
    final screenName = p.basename(screenDir.path);
    test('screen golden matches generated previews: $screenName', () async {
      final expectedDir = Directory(p.join(screenDir.path, 'expected'));
      expect(
        expectedDir.existsSync(),
        isTrue,
        reason: 'Missing expected/ directory in ${screenDir.path}',
      );

      final tmp = Directory.systemTemp.createTempSync('screen_golden_');
      addTearDown(() => tmp.deleteSync(recursive: true));

      _copyDir(screenDir, tmp, skipNames: const {'expected'});
      _ensureScaffold(tmp, screenName);

      SplashGenerator.generateFromYaml(projectRoot: tmp.path);

      final shotsDir = p.join(tmp.path, 'screenshots');
      await ScreenshotRenderer.run(
        projectRoot: tmp.path,
        outputDir: shotsDir,
      );

      final outFlavorDir = p.join(shotsDir, screenName, 'default');
      final expectedFiles = expectedDir
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.png'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));
      expect(expectedFiles, isNotEmpty);

      for (final expectedFile in expectedFiles) {
        final name = p.basenameWithoutExtension(expectedFile.path);
        final generatedWebp = _resolveGeneratedWebp(
          outFlavorDir: outFlavorDir,
          projectName: screenName,
          expectedBaseName: name,
        );
        expect(
          generatedWebp.existsSync(),
          isTrue,
          reason: 'Missing generated preview ${generatedWebp.path}',
        );

        final actualPng = _webpToPngBytes(generatedWebp.readAsBytesSync());
        final expectedPng = expectedFile.readAsBytesSync();
        final diff = PixelDiff.comparePngBytes(expectedPng, actualPng);
        final similarity = (1.0 - diff.diffRatio) * 100.0;
        expect(
          similarity,
          greaterThanOrEqualTo(99.5),
          reason: '$screenName/$name similarity ${similarity.toStringAsFixed(2)}% '
              '< 99.5%',
        );
      }

      // Ensure native Android matches Flutter preview across 0%, 50%, 100%.
      for (final frame in const ['first_0', 'middle_50', 'end_100']) {
        final andFile = File(
          p.join(
            outFlavorDir,
            'android',
            '${screenName}_default_android_$frame.webp',
          ),
        );
        final fltFile = File(
          p.join(
            outFlavorDir,
            'flutter',
            '${screenName}_default_flutter_android_$frame.webp',
          ),
        );
        final diff = PixelDiff.comparePngBytes(
          _webpToPngBytes(fltFile.readAsBytesSync()),
          _webpToPngBytes(andFile.readAsBytesSync()),
        );
        final sim = (1.0 - diff.diffRatio) * 100.0;
        expect(
          sim,
          greaterThanOrEqualTo(98.0),
          reason: '$screenName android vs flutter ($frame) '
              '${sim.toStringAsFixed(2)}% < 98.0%',
        );
      }

      // Ensure native iOS matches Flutter preview on macOS (Xcode available).
      if (Platform.isMacOS) {
        for (final frame in const ['first_0', 'middle_50', 'end_100']) {
          final iosFile = File(
            p.join(
              outFlavorDir,
              'ios',
              'native',
              '${screenName}_default_ios_native_$frame.webp',
            ),
          );
          final fltFile = File(
            p.join(
              outFlavorDir,
              'flutter',
              '${screenName}_default_flutter_$frame.webp',
            ),
          );
          final diff = PixelDiff.comparePngBytes(
            _webpToPngBytes(fltFile.readAsBytesSync()),
            _webpToPngBytes(iosFile.readAsBytesSync()),
          );
          final sim = (1.0 - diff.diffRatio) * 100.0;
          expect(
            sim,
            greaterThanOrEqualTo(98.0),
            reason: '$screenName ios_native vs flutter ($frame) '
                '${sim.toStringAsFixed(2)}% < 98.0%',
          );
        }
      }
    });
  }
}

File _resolveGeneratedWebp({
  required String outFlavorDir,
  required String projectName,
  required String expectedBaseName,
}) {
  final subDir = expectedBaseName.startsWith('flutter') ? 'flutter' : 'android';
  return File(
    p.join(
      outFlavorDir,
      subDir,
      '${projectName}_default_$expectedBaseName.webp',
    ),
  );
}

Uint8List _webpToPngBytes(Uint8List webpBytes) {
  final decoded = img.decodeWebP(webpBytes);
  if (decoded == null) {
    throw StateError('Failed to decode generated WebP preview');
  }
  return Uint8List.fromList(img.encodePng(decoded));
}

void _copyDir(
  Directory src,
  Directory dst, {
  Set<String> skipNames = const {},
}) {
  dst.createSync(recursive: true);
  for (final entity in src.listSync()) {
    final base = p.basename(entity.path);
    if (skipNames.contains(base)) continue;
    if (entity is Directory) {
      _copyDir(entity, Directory(p.join(dst.path, base)));
    } else if (entity is File) {
      entity.copySync(p.join(dst.path, base));
    }
  }
}

void _ensureScaffold(Directory root, String projectName) {
  final pubspec = File(p.join(root.path, 'pubspec.yaml'));
  if (!pubspec.existsSync()) {
    pubspec.writeAsStringSync('name: $projectName\n');
  }

  final manifest = File(
    p.join(root.path, 'android', 'app', 'src', 'main', 'AndroidManifest.xml'),
  );
  if (!manifest.existsSync()) {
    manifest
      ..createSync(recursive: true)
      ..writeAsStringSync('''
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <application android:label="$projectName">
        <activity android:name=".MainActivity" android:exported="true">
            <intent-filter>
                <action android:name="android.intent.action.MAIN"/>
                <category android:name="android.intent.category.LAUNCHER"/>
            </intent-filter>
        </activity>
    </application>
</manifest>
''');
  }

  final gradle = File(p.join(root.path, 'android', 'app', 'build.gradle'));
  if (!gradle.existsSync()) {
    gradle
      ..createSync(recursive: true)
      ..writeAsStringSync(
        'android { defaultConfig { applicationId "com.example.example" } }\n',
      );
  }

  final plist = File(p.join(root.path, 'ios', 'Runner', 'Info.plist'));
  if (!plist.existsSync()) {
    plist
      ..createSync(recursive: true)
      ..writeAsStringSync('''
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict></dict></plist>
''');
  }
}
