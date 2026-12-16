import 'dart:io';

import 'package:flutter_custom_native_splash/generator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
      'SplashGenerator.remove deletes generated files and reverts '
      'manifest & AppDelegate', () {
    final tempRoot = Directory.systemTemp.createTempSync('fcns_remove_test_');
    try {
      Directory('${tempRoot.path}/android/app/src/main/kotlin/com/example/app')
          .createSync(recursive: true);
      File('${tempRoot.path}/android/app/build.gradle.kts').writeAsStringSync(
        'android {\n  namespace = "com.example.app"\n}\n',
      );
      const originalManifest = '''
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <application android:label="app">
        <activity
            android:name=".MainActivity"
            android:exported="true"
            android:theme="@style/LaunchTheme">
            <intent-filter>
                <action android:name="android.intent.action.MAIN"/>
                <category android:name="android.intent.category.LAUNCHER"/>
            </intent-filter>
        </activity>
    </application>
</manifest>
''';
      File('${tempRoot.path}/android/app/src/main/AndroidManifest.xml')
          .writeAsStringSync(originalManifest);

      Directory('${tempRoot.path}/ios/Runner/Base.lproj')
          .createSync(recursive: true);
      Directory('${tempRoot.path}/ios/Runner/Assets.xcassets')
          .createSync(recursive: true);
      const originalAppDelegate = '''
import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
''';
      File('${tempRoot.path}/ios/Runner/AppDelegate.swift')
          .writeAsStringSync(originalAppDelegate);
      File('${tempRoot.path}/ios/Runner/Info.plist')
          .writeAsStringSync('<plist><dict></dict></plist>');
      File('${tempRoot.path}/ios/Runner/Base.lproj/LaunchScreen.storyboard')
          .writeAsStringSync('<document/>');

      SplashGenerator.generate(
        projectRoot: tempRoot.path,
        config: const SplashConfig(
          androidPackageName: 'com.example.app',
          channelName: 'com.example.app/splash',
        ),
      );

      expect(
        File('${tempRoot.path}/android/app/src/main/kotlin/com/example/app/SplashActivity.kt')
            .existsSync(),
        isTrue,
      );
      expect(
        File('${tempRoot.path}/android/app/src/main/res/layout/activity_splash.xml')
            .existsSync(),
        isTrue,
      );
      expect(
        File('${tempRoot.path}/ios/Runner/AppDelegate.swift')
            .readAsStringSync(),
        contains('SplashOverlay.install()'),
      );

      final removed = SplashGenerator.remove(projectRoot: tempRoot.path);
      expect(removed.allFiles, isNotEmpty);

      expect(
        File('${tempRoot.path}/android/app/src/main/kotlin/com/example/app/SplashActivity.kt')
            .existsSync(),
        isFalse,
      );
      expect(
        File('${tempRoot.path}/android/app/src/main/res/layout/activity_splash.xml')
            .existsSync(),
        isFalse,
      );

      final revertedManifest =
          File('${tempRoot.path}/android/app/src/main/AndroidManifest.xml')
              .readAsStringSync();
      expect(revertedManifest, originalManifest);

      final revertedAppDelegate =
          File('${tempRoot.path}/ios/Runner/AppDelegate.swift')
              .readAsStringSync();
      expect(revertedAppDelegate, originalAppDelegate);

      final revertedStoryboard =
          File('${tempRoot.path}/ios/Runner/Base.lproj/LaunchScreen.storyboard')
              .readAsStringSync();
      expect(revertedStoryboard, '<document/>');

      expect(SplashBackup.hasBackup(tempRoot.path), isFalse);
    } finally {
      tempRoot.deleteSync(recursive: true);
    }
  });
}
