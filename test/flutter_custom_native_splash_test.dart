import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_custom_native_splash/flutter_custom_native_splash.dart';
import 'package:flutter_custom_native_splash/generator.dart';
import 'package:flutter_test/flutter_test.dart';

// Enforces 100% line coverage across lib/src/*.dart.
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
    test('uses default channelName when no channel is passed', () async {
      final calls = <MethodCall>[];
      const customName = 'com.example.custom/splash';
      FlutterCustomNativeSplash.channelName = customName;
      addTearDown(() {
        FlutterCustomNativeSplash.channelName =
            FlutterCustomNativeSplash.defaultChannelName;
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(const MethodChannel(customName), null);
      });

      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(const MethodChannel(customName), (
        call,
      ) async {
        calls.add(call);
        return null;
      });

      await FlutterCustomNativeSplash.setProgress(33);
      await FlutterCustomNativeSplash.hide();

      expect(calls.length, 2);
      expect(calls[0].method, 'setProgress');
      expect(calls[0].arguments, 33);
      expect(calls[1].method, 'hideSplash');
    });

    test('listen updates percent ValueNotifier from native onProgress',
        () async {
      const ch = MethodChannel('com.example.listen/splash');
      FlutterCustomNativeSplash.listen(channel: ch);
      const codec = StandardMethodCodec();
      await TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .handlePlatformMessage(
        ch.name,
        codec.encodeMethodCall(const MethodCall('onProgress', 67)),
        (_) {},
      );
      expect(FlutterCustomNativeSplash.percent.value, 67);
    });

    testWidgets('builder passes live native percent as widget parameter',
        (tester) async {
      const ch = MethodChannel('com.example.builder/splash');
      FlutterCustomNativeSplash.percent.value = 0;
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: FlutterCustomNativeSplash.builder(
            channel: ch,
            builder: (_, percent) => Text('Load $percent%'),
          ),
        ),
      );
      expect(find.text('Load 0%'), findsOneWidget);

      const codec = StandardMethodCodec();
      await TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .handlePlatformMessage(
        ch.name,
        codec.encodeMethodCall(const MethodCall('onProgress', 85)),
        (_) {},
      );
      await tester.pump();
      expect(find.text('Load 85%'), findsOneWidget);
    });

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

    test('setProgress and hide ignore PlatformException', () async {
      const channel = MethodChannel('error_splash_channel');
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
        throw PlatformException(code: 'ERR', message: 'failed');
      });
      addTearDown(() {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, null);
      });

      await FlutterCustomNativeSplash.setProgress(50, channel: channel);
      await FlutterCustomNativeSplash.hide(channel: channel);
    });

    testWidgets(
      'completeAfterFirstFrame ramps progress after frame and hides splash',
      (tester) async {
        final calls = <MethodCall>[];
        const channel = MethodChannel('frame_splash_channel');
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, (call) async {
          calls.add(call);
          return null;
        });
        addTearDown(() {
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
              .setMockMethodCallHandler(channel, null);
        });

        await tester.pumpWidget(const MaterialApp(home: SizedBox()));

        FlutterCustomNativeSplash.completeAfterFirstFrame(
          startPercent: 95,
          stepPercent: 3,
          tickInterval: const Duration(milliseconds: 20),
          channel: channel,
        );

        // Trigger post-frame callback.
        await tester.pump();
        // Tick 1: 95 + 3 = 98 -> setProgress(98)
        await tester.pump(const Duration(milliseconds: 20));
        // Tick 2: 98 + 3 = 101 >= 100 -> cancel timer + hideSplash
        await tester.pump(const Duration(milliseconds: 20));

        expect(calls.length, 2);
        expect(calls[0].method, 'setProgress');
        expect(calls[0].arguments, 98);
        expect(calls[1].method, 'hideSplash');
      },
    );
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
      expect(result.allFiles, [...result.iosFiles, ...result.androidFiles]);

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
      expect(
        manifest,
        contains('android:name="com.example.demo_app.SplashActivity"'),
      );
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

    test('respects includeIos and includeAndroid flags', () {
      final iosOnly = SplashGenerator.generate(
        projectRoot: tempRoot.path,
        includeAndroid: false,
      );
      expect(iosOnly.iosFiles, isNotEmpty);
      expect(iosOnly.androidFiles, isEmpty);

      final androidOnly = SplashGenerator.generate(
        projectRoot: tempRoot.path,
        includeIos: false,
      );
      expect(androidOnly.iosFiles, isEmpty);
      expect(androidOnly.androidFiles, isNotEmpty);
    });

    test('AndroidManifest update is idempotent on second run', () {
      SplashGenerator.generate(projectRoot: tempRoot.path);
      SplashGenerator.generate(projectRoot: tempRoot.path);

      final manifest = File(
        '${tempRoot.path}/android/app/src/main/AndroidManifest.xml',
      ).readAsStringSync();
      expect(
        RegExp(
          r'android:name="com\.example\.demo_app\.SplashActivity"',
        ).allMatches(manifest).length,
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

    test('throws StateError when Android or iOS directories are missing', () {
      final emptyDir = Directory.systemTemp.createTempSync('empty_splash_');
      addTearDown(() => emptyDir.deleteSync(recursive: true));

      expect(
        () => AndroidSplashGenerator.generate(
          projectRoot: emptyDir.path,
          config: const SplashConfig(),
        ),
        throwsStateError,
      );
      expect(
        () => IosSplashGenerator.generate(
          projectRoot: emptyDir.path,
          config: const SplashConfig(),
        ),
        throwsStateError,
      );
    });

    test(
      'detectPackageName uses applicationId, MainActivity.kt, or throws',
      () {
        final root = Directory.systemTemp.createTempSync('pkg_detect_');
        addTearDown(() => root.deleteSync(recursive: true));
        Directory('${root.path}/android/app/src/main/kotlin/com/test/app')
            .createSync(recursive: true);

        // No gradle, no MainActivity.kt -> throws StateError
        expect(
          () => AndroidSplashGenerator.detectPackageName(root.path),
          throwsStateError,
        );

        // Fallback to MainActivity.kt package declaration
        final mainKt = File(
          '${root.path}/android/app/src/main/kotlin/com/test/app/MainActivity.kt',
        )..writeAsStringSync('package com.test.from_kt\nclass MainActivity {}');
        expect(
          AndroidSplashGenerator.detectPackageName(root.path),
          'com.test.from_kt',
        );
        mainKt.deleteSync();

        // Fallback to applicationId in build.gradle
        File('${root.path}/android/app/build.gradle').writeAsStringSync('''
android {
    defaultConfig {
        applicationId "com.test.from_app_id"
    }
}
''');
        expect(
          AndroidSplashGenerator.detectPackageName(root.path),
          'com.test.from_app_id',
        );
      },
    );

    test(
      'iOS image resolution uses LaunchImage or copies AppIcon fallback',
      () {
        final launchSet = Directory(
          '${tempRoot.path}/ios/Runner/Assets.xcassets/LaunchImage.imageset',
        )..createSync(recursive: true);
        final smallPlaceholder = File('${launchSet.path}/LaunchImage.png')
          ..writeAsBytesSync(List<int>.filled(64, 1));

        final appIconDir = Directory(
          '${tempRoot.path}/ios/Runner/Assets.xcassets/AppIcon.appiconset',
        )..createSync(recursive: true);
        File('${appIconDir.path}/Icon-App-1024x1024@1x.png')
            .writeAsBytesSync(List<int>.filled(1024, 7));

        IosSplashGenerator.generate(
          projectRoot: tempRoot.path,
          config: const SplashConfig(),
        );

        // Placeholder replaced with copied AppIcon and Contents.json written.
        expect(smallPlaceholder.lengthSync(), 1024);
        expect(
          File('${launchSet.path}/Contents.json').existsSync(),
          isTrue,
        );

        // Second run sees real image (> 512 bytes) and keeps it directly.
        IosSplashGenerator.generate(
          projectRoot: tempRoot.path,
          config: const SplashConfig(),
        );
        expect(smallPlaceholder.lengthSync(), 1024);
      },
    );

    test(
      'IosSplashGenerator builders support defaults and percent-only layout',
      () {
        const config = SplashConfig(
          showProgressBar: false,
        );
        final storyboard = IosSplashGenerator.buildLaunchScreenStoryboard(
          config,
        );
        expect(storyboard, contains('LBL-00-Pct'));
        expect(storyboard, contains('BTM-00-Pct'));
        expect(storyboard, isNot(contains('TRK-00-Bar')));

        final appDelegate = IosSplashGenerator.buildAppDelegateSwift(config);
        expect(appDelegate, contains('UIImage(named: "LaunchImage")'));
      },
    );

    test('detectLauncherActivity resolves AudioServiceActivity and fallback',
        () {
      const audioManifest = '''
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
  <application>
    <activity android:name="com.ryanheise.audioservice.AudioServiceActivity">
      <intent-filter>
        <action android:name="android.intent.action.MAIN"/>
        <category android:name="android.intent.category.LAUNCHER"/>
      </intent-filter>
    </activity>
  </application>
</manifest>
''';
      expect(
        AndroidSplashGenerator.detectLauncherActivity(
          audioManifest,
          'cz.pixelfield.pistemapper',
        ),
        'com.ryanheise.audioservice.AudioServiceActivity',
      );

      const postSwapManifest = '''
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
  <application>
    <activity android:name=".SplashActivity">
      <intent-filter>
        <category android:name="android.intent.category.LAUNCHER"/>
      </intent-filter>
    </activity>
    <activity android:name="com.ryanheise.audioservice.AudioServiceActivity"/>
  </application>
</manifest>
''';
      expect(
        AndroidSplashGenerator.detectLauncherActivity(
          postSwapManifest,
          'cz.pixelfield.pistemapper',
        ),
        'com.ryanheise.audioservice.AudioServiceActivity',
      );
      expect(
        AndroidSplashGenerator.detectLauncherActivity(
          '<manifest/>',
          'cz.pixelfield.pistemapper',
        ),
        'cz.pixelfield.pistemapper.MainActivity',
      );
    });
  });
}
