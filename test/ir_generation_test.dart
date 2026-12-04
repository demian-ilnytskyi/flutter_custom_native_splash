import 'dart:io';

import 'package:flutter_custom_native_splash/generator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('IR & YAML Splash Generation', () {
    late Directory tempRoot;

    setUp(() {
      tempRoot = Directory.systemTemp.createTempSync('ir_gen_test_');
      File('${tempRoot.path}/pubspec.yaml').writeAsStringSync('''
name: demo_app
environment:
  sdk: ">=3.0.0 <4.0.0"
''');
      Directory('${tempRoot.path}/ios/Runner/Base.lproj')
          .createSync(recursive: true);
      File('${tempRoot.path}/ios/Runner/Info.plist').writeAsStringSync('''
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict><key>CFBundleName</key><string>demo</string></dict></plist>
''');
      Directory('${tempRoot.path}/android/app/src/main')
          .createSync(recursive: true);
      File('${tempRoot.path}/android/app/build.gradle.kts').writeAsStringSync(
        'android {\n  namespace = "com.example.demo_app"\n}\n',
      );
      File('${tempRoot.path}/android/app/src/main/AndroidManifest.xml')
          .writeAsStringSync('''
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
  <application android:label="demo_app">
    <activity android:name=".MainActivity" android:exported="true">
      <intent-filter>
        <action android:name="android.intent.action.MAIN"/>
        <category android:name="android.intent.category.LAUNCHER"/>
      </intent-filter>
    </activity>
  </application>
</manifest>
''');
      Directory('${tempRoot.path}/assets/images').createSync(recursive: true);
      File('${tempRoot.path}/assets/images/bg.jpg')
          .writeAsBytesSync([1, 2, 3, 4]);
      File('${tempRoot.path}/assets/images/logo.png')
          .writeAsBytesSync([5, 6, 7, 8]);
    });

    tearDown(() {
      if (tempRoot.existsSync()) tempRoot.deleteSync(recursive: true);
    });

    test(
        'generateFromYaml Mode 1 converts Flutter splash_page to iOS & Android',
        () {
      Directory('${tempRoot.path}/lib/pages/splash_page')
          .createSync(recursive: true);
      File('${tempRoot.path}/lib/pages/splash_page/splash_page.dart')
          .writeAsStringSync('''
import 'dart:ui';
import 'package:flutter/material.dart';

class SplashPage extends StatelessWidget {
  const SplashPage({super.key});
  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset('assets/images/bg.jpg', fit: BoxFit.cover),
        Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(38),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 32, sigmaY: 32),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: const Color(0x52D9EDFF),
                    borderRadius: BorderRadius.circular(38),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(height: 24),
                      Image.asset('assets/images/logo.png', width: 70, height: 70),
                      const Text(
                        'Piste Mapper',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF1A1A1A),
                        ),
                      ),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: const Color(0xFFD3E0EF),
                          borderRadius: BorderRadius.circular(100),
                        ),
                        child: SizedBox(
                          width: double.infinity,
                          height: 6,
                          child: TweenAnimationBuilder<double>(
                            tween: Tween<double>(begin: 0, end: 1),
                            duration: const Duration(seconds: 5),
                            builder: (context, value, child) =>
                                FractionallySizedBox(
                              widthFactor: value,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: const Color(0xFF5985B5),
                                  borderRadius: BorderRadius.circular(100),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
''');
      File('${tempRoot.path}/flutter_custom_native_splash.yaml')
          .writeAsStringSync('''
flutter_splash: lib/pages/splash_page/splash_page.dart
channel_name: com.example.demo_app/splash
''');

      final result =
          SplashGenerator.generateFromYaml(projectRoot: tempRoot.path);
      expect(result.iosFiles, isNotEmpty);
      expect(result.androidFiles, isNotEmpty);
      expect(result.assetFiles, isNotEmpty);

      final appDelegate = File(
        '${tempRoot.path}/ios/Runner/AppDelegate.swift',
      ).readAsStringSync();
      expect(appDelegate, contains('CIGaussianBlur'));
      expect(appDelegate, contains('UIImage(named: "splash_bg")'));
      expect(appDelegate, contains('UIImage(named: "splash_logo")'));
      expect(appDelegate, contains('Piste Mapper'));
      expect(appDelegate, contains('com.example.demo_app/splash'));

      final storyboard = File(
        '${tempRoot.path}/ios/Runner/Base.lproj/LaunchScreen.storyboard',
      ).readAsStringSync();
      expect(storyboard, isNot(contains('userDefinedRuntimeAttribute')));

      final activityXml = File(
        '${tempRoot.path}/android/app/src/main/res/layout/activity_splash.xml',
      ).readAsStringSync();
      expect(activityXml, contains('@drawable/splash_bg'));
      expect(activityXml, contains('@drawable/splash_logo'));
      expect(activityXml, contains('Piste Mapper'));
      expect(activityXml, contains('splash_progress'));
    });

    test('generateFromYaml Mode 2 supports platform enable/disable toggles',
        () {
      File('${tempRoot.path}/flutter_custom_native_splash.yaml')
          .writeAsStringSync('''
ios: false
android: true
background_color: "#111827"
icon: assets/images/logo.png
title: Demo App
subtitle: Starting...
''');
      final androidOnly =
          SplashGenerator.generateFromYaml(projectRoot: tempRoot.path);
      expect(androidOnly.iosFiles, isEmpty);
      expect(androidOnly.androidFiles, isNotEmpty);

      File('${tempRoot.path}/flutter_custom_native_splash.yaml')
          .writeAsStringSync('''
ios: true
android: false
background_color: "#111827"
icon: assets/images/logo.png
''');
      final iosOnly =
          SplashGenerator.generateFromYaml(projectRoot: tempRoot.path);
      expect(iosOnly.iosFiles, isNotEmpty);
      expect(iosOnly.androidFiles, isEmpty);
    });

    test('generateFromIr renders Row, Svg, Align, Positioned, and throws', () {
      const ir = SplashScreenIr(
        backgroundColor: SplashColor(0xFF0F172A),
        root: StackNode(
          expand: true,
          children: [
            PositionedNode(
              top: 30,
              left: 0,
              right: 0,
              usesSafeTop: true,
              child: AlignNode(
                child: TextNode(
                  text: 'Top Header',
                  textAlign: 'center',
                  style: SplashTextStyle(
                    fontSize: 15,
                    fontWeight: 700,
                    color: SplashColor(0xFFE8BB53),
                  ),
                ),
              ),
            ),
            PositionedNode(
              topRelativeToHeight: 0.665,
              topOffset: -29,
              left: 0,
              right: 0,
              child: SizedBoxNode(
                width: 120,
                height: 40,
                child: RowNode(
                  children: [
                    SvgAssetNode(assetPath: 'assets/svg/tip.svg'),
                    PercentTextNode(color: SplashColor(0xFFFFFFFF)),
                  ],
                ),
              ),
            ),
            PositionedNode(
              bottom: 40,
              left: 48,
              right: 48,
              usesSafeBottom: true,
              child: ProgressBarNode(),
            ),
          ],
        ),
      );

      final result = SplashGenerator.generateFromIr(
        projectRoot: tempRoot.path,
        ir: ir,
      );
      expect(result.iosFiles, isNotEmpty);
      expect(result.androidFiles, isNotEmpty);

      const minimalIr = SplashScreenIr(
        root: SafeAreaNode(
          child: ExpandedNode(
            child: ColumnNode(
              children: [
                SizedBoxNode(height: 12),
                SizedBoxNode(width: 12, height: 12),
              ],
            ),
          ),
        ),
      );
      final minimalRes = SplashGenerator.generateFromIr(
        projectRoot: tempRoot.path,
        ir: minimalIr,
      );
      expect(minimalRes.iosFiles, isNotEmpty);
      expect(minimalRes.androidFiles, isNotEmpty);

      // AndroidManifest missing -> falls back to default MainActivity
      File('${tempRoot.path}/android/app/src/main/AndroidManifest.xml')
          .deleteSync();
      final noManifestRes = SplashGenerator.generateFromIr(
        projectRoot: tempRoot.path,
        ir: minimalIr,
      );
      expect(noManifestRes.androidFiles, isNotEmpty);

      final emptyDir = Directory.systemTemp.createTempSync('ir_missing_');
      addTearDown(() => emptyDir.deleteSync(recursive: true));
      expect(
        () => IosSplashGenerator.generateFromIr(
          projectRoot: emptyDir.path,
          config: const SplashConfig(),
          ir: ir,
          assets: const AssetMapping(
            iosNames: {},
            androidDrawables: {},
            copiedFiles: [],
          ),
        ),
        throwsStateError,
      );
      expect(
        () => AndroidSplashGenerator.generateFromIr(
          projectRoot: emptyDir.path,
          config: const SplashConfig(),
          ir: ir,
          assets: const AssetMapping(
            iosNames: {},
            androidDrawables: {},
            copiedFiles: [],
          ),
        ),
        throwsStateError,
      );
    });

    test('generateFromYaml supports multi-flavor Android resource sets', () {
      File('${tempRoot.path}/lib/flavor_splash.dart')
        ..createSync(recursive: true)
        ..writeAsStringSync('''
import 'package:flutter/material.dart';
class FlavorConfig {
  static String currentFlavor = 'Flavor.general';
}
class FlavorSplash extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return FlavorConfig.currentFlavor == 'Flavor.varsity'
        ? Stack(children: [
            Positioned(top: size.height * 0.5, child: Text('VARSITY TRIP')),
          ])
        : Column(children: [
            Expanded(child: Center(child: Text('GENERAL'))),
          ]);
  }
}
''');
      File('${tempRoot.path}/flutter_custom_native_splash.yaml')
          .writeAsStringSync('''
flutter_splash: lib/flavor_splash.dart
flavors:
  default: general
  varsity: varsity
''');
      final res = SplashGenerator.generateFromYaml(projectRoot: tempRoot.path);
      expect(res.androidFiles, isNotEmpty);

      final defaultXml = File(
        '${tempRoot.path}/android/app/src/default/res/layout/activity_splash.xml',
      ).readAsStringSync();
      expect(defaultXml, contains('GENERAL'));

      final varsityXml = File(
        '${tempRoot.path}/android/app/src/varsity/res/layout/activity_splash.xml',
      ).readAsStringSync();
      expect(varsityXml, contains('VARSITY TRIP'));

      final varsityMetrics = File(
        '${tempRoot.path}/android/app/src/varsity/res/values/splash_metrics.xml',
      ).readAsStringSync();
      expect(varsityMetrics, contains('splash_pos_0|rel|0.5|0.0|0|0'));

      // Mode 2 with flavors
      File('${tempRoot.path}/flutter_custom_native_splash.yaml')
          .writeAsStringSync('''
title: Shared App
flavors:
  - varsity
''');
      final mode2Res =
          SplashGenerator.generateFromYaml(projectRoot: tempRoot.path);
      expect(mode2Res.androidFiles, isNotEmpty);

      // Standalone per-flavor YAML file without main config file
      File('${tempRoot.path}/flutter_custom_native_splash.yaml').deleteSync();
      File('${tempRoot.path}/flutter_custom_native_splash-promo.yaml')
          .writeAsStringSync('''
title: Promo Only
background_color: "#334455"
''');
      File('${tempRoot.path}/ios/Runner/LaunchScreen-promo.storyboard')
          .writeAsStringSync('<document/>');
      final promoOnly =
          SplashGenerator.generateFromYaml(projectRoot: tempRoot.path);
      expect(promoOnly.androidFiles, isNotEmpty);
      expect(
        File('${tempRoot.path}/ios/Runner/LaunchScreen-promo.storyboard')
            .readAsStringSync(),
        contains('Promo Only'),
      );
    });
  });
}
