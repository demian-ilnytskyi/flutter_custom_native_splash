import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_custom_native_splash/flutter_custom_native_splash.dart';
import 'package:flutter_custom_native_splash/generator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SplashConfig', () {
    test('parseHexRgb parses 6-digit hex colors', () {
      expect(SplashConfig.parseHexRgb('#FFFFFF'), (r: 255, g: 255, b: 255));
      expect(SplashConfig.parseHexRgb('111827'), (r: 17, g: 24, b: 39));
    });

    test('parseHexRgb throws on invalid hex', () {
      expect(() => SplashConfig.parseHexRgb('#FFF'), throwsArgumentError);
    });
  });

  group('FlutterCustomNativeSplash', () {
    test('setProgress clamps values and invokes MethodChannel', () async {
      final calls = <MethodCall>[];
      const channel = MethodChannel('test_splash_channel');
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
        calls.add(call);
        return null;
      });
      addTearDown(() {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, null);
      });

      await FlutterCustomNativeSplash.setProgress(-10, channel: channel);
      await FlutterCustomNativeSplash.setProgress(45, channel: channel);
      await FlutterCustomNativeSplash.setProgress(150, channel: channel);
      await FlutterCustomNativeSplash.hide(channel: channel);

      expect(calls.length, 4);
      expect(calls[0].method, 'setProgress');
      expect(calls[0].arguments, 0);
      expect(calls[1].arguments, 45);
      expect(calls[2].arguments, 100);
      expect(calls[3].method, 'hideSplash');
    });

    test('setProgress and hide ignore MissingPluginException', () async {
      const channel = MethodChannel('missing_splash_channel');
      await FlutterCustomNativeSplash.setProgress(50, channel: channel);
      await FlutterCustomNativeSplash.hide(channel: channel);
    });
  });

  group('SplashGenerator', () {
    late Directory tempRoot;

    setUp(() {
      tempRoot = Directory.systemTemp.createTempSync('splash_gen_test_');
      Directory(
        '${tempRoot.path}/ios/Runner/Base.lproj',
      ).createSync(recursive: true);
      File('${tempRoot.path}/ios/Runner/Info.plist').writeAsStringSync('''
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
\t<key>CFBundleName</key>
\t<string>test_app</string>
\t<key>UIMainStoryboardFile</key>
\t<string>Main</string>
</dict>
</plist>
''');

      Directory(
        '${tempRoot.path}/android/app/src/main',
      ).createSync(recursive: true);
      File('${tempRoot.path}/android/app/build.gradle.kts').writeAsStringSync(
        '''
android {
    namespace = "com.example.demo_app"
}
''',
      );
      File(
        '${tempRoot.path}/android/app/src/main/AndroidManifest.xml',
      ).writeAsStringSync('''
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <application android:label="demo_app">
        <activity
            android:name=".MainActivity"
            android:exported="true">
            <intent-filter>
                <action android:name="android.intent.action.MAIN"/>
                <category android:name="android.intent.category.LAUNCHER"/>
            </intent-filter>
        </activity>
    </application>
</manifest>
''');
    });

    tearDown(() {
      if (tempRoot.existsSync()) {
        tempRoot.deleteSync(recursive: true);
      }
    });

    test('generates both iOS and Android splash files', () {
      const config = SplashConfig(
        progressFillColorHex: '#2563EB',
        channelName: 'com.example.demo_app/splash',
        minDurationMs: 1200,
        maxTimeoutMs: 6000,
      );

      final result = SplashGenerator.generate(
        projectRoot: tempRoot.path,
        config: config,
      );

      expect(result.iosFiles.length, 3);
      expect(result.androidFiles.length, 6);

      final appDelegate = File(
        '${tempRoot.path}/ios/Runner/AppDelegate.swift',
      ).readAsStringSync();
      expect(appDelegate, contains('class SplashViewController'));
      expect(appDelegate, contains('com.example.demo_app/splash'));
      expect(appDelegate, contains('1.200'));

      final storyboard = File(
        '${tempRoot.path}/ios/Runner/Base.lproj/LaunchScreen.storyboard',
      ).readAsStringSync();
      expect(storyboard, contains('image="LaunchImage"'));
      expect(storyboard, contains('red="1.000000"'));

      final infoPlist = File(
        '${tempRoot.path}/ios/Runner/Info.plist',
      ).readAsStringSync();
      expect(infoPlist, contains('<key>UIApplicationSceneManifest</key>'));
      expect(infoPlist, contains('SceneDelegate'));

      final splashKt = File(
        '${tempRoot.path}/android/app/src/main/kotlin/com/example/demo_app/SplashActivity.kt',
      ).readAsStringSync();
      expect(splashKt, contains('package com.example.demo_app'));
      expect(splashKt, contains('com.example.demo_app/splash'));
      expect(splashKt, contains('MIN_SPLASH_DURATION_MS = 1200L'));

      final mainKt = File(
        '${tempRoot.path}/android/app/src/main/kotlin/com/example/demo_app/MainActivity.kt',
      ).readAsStringSync();
      expect(mainKt, contains('provideFlutterEngine'));

      final manifest = File(
        '${tempRoot.path}/android/app/src/main/AndroidManifest.xml',
      ).readAsStringSync();
      expect(manifest, contains('android:name=".SplashActivity"'));
      expect(
        RegExp(
          r'android\.intent\.category\.LAUNCHER',
        ).allMatches(manifest).length,
        1,
      );

      final progressXml = File(
        '${tempRoot.path}/android/app/src/main/res/drawable/splash_progress.xml',
      ).readAsStringSync();
      expect(progressXml, contains('#2563EB'));
    });

    test('AndroidManifest update is idempotent on second run', () {
      SplashGenerator.generate(projectRoot: tempRoot.path);
      SplashGenerator.generate(projectRoot: tempRoot.path);

      final manifest = File(
        '${tempRoot.path}/android/app/src/main/AndroidManifest.xml',
      ).readAsStringSync();
      expect(
        RegExp(r'android:name="\.SplashActivity"').allMatches(manifest).length,
        1,
      );
    });

    test('Info.plist replaces existing FlutterSceneDelegate', () {
      const input = '''
<plist version="1.0"><dict>
  <key>UIApplicationSceneManifest</key>
  <dict>
    <key>UISceneDelegateClassName</key>
    <string>FlutterSceneDelegate</string>
  </dict>
</dict></plist>''';
      final result = IosSplashGenerator.updateInfoPlist(input);
      expect(result, contains(r'$(PRODUCT_MODULE_NAME).SceneDelegate'));
      expect(result, isNot(contains('FlutterSceneDelegate')));
    });
  });
}
