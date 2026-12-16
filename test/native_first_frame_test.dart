import 'dart:io';

import 'package:flutter_custom_native_splash/src/android_generator.dart';
import 'package:flutter_custom_native_splash/src/android_ir_renderer.dart';
import 'package:flutter_custom_native_splash/src/asset_copier.dart';
import 'package:flutter_custom_native_splash/src/config.dart';
import 'package:flutter_custom_native_splash/src/ios_generator.dart';
import 'package:flutter_custom_native_splash/src/ios_ir_renderer.dart';
import 'package:flutter_custom_native_splash/src/splash_ir.dart';
import 'package:flutter_test/flutter_test.dart';

const _noAssets = AssetMapping(
  androidDrawables: {},
  iosNames: {},
  copiedFiles: [],
);

String _splashActivityFor(String targetActivity) {
  final dir = Directory.systemTemp.createTempSync('engine_id_');
  addTearDown(() => dir.deleteSync(recursive: true));
  final mainDir = '${dir.path}/main';
  final kotlinDir = '$mainDir/kotlin/com/example/app';
  Directory(kotlinDir).createSync(recursive: true);
  AndroidIrRenderer.writeFiles(
    mainDirPath: mainDir,
    kotlinDirPath: kotlinDir,
    packageName: 'com.example.app',
    targetActivity: targetActivity,
    config: const SplashConfig(),
    ir: const SplashScreenIr(root: SizedBoxNode()),
    assets: _noAssets,
  );
  return File('$kotlinDir/SplashActivity.kt').readAsStringSync();
}

void main() {
  test('Android cold start pre-builds the splash tree off the main thread', () {
    final dir = Directory.systemTemp.createTempSync('prewarm_');
    addTearDown(() => dir.deleteSync(recursive: true));
    final mainDir = '${dir.path}/main';
    final kotlinDir = '$mainDir/kotlin/com/example/app';
    Directory(kotlinDir).createSync(recursive: true);
    AndroidIrRenderer.writeFiles(
      mainDirPath: mainDir,
      kotlinDirPath: kotlinDir,
      packageName: 'com.example.app',
      targetActivity: 'com.example.app.MainActivity',
      config: const SplashConfig(),
      ir: const SplashScreenIr(root: SizedBoxNode()),
      assets: _noAssets,
    );
    final prewarm = File('$kotlinDir/SplashPrewarm.kt').readAsStringSync();
    expect(prewarm, startsWith('package com.example.app\n'));
    expect(prewarm, contains('class SplashPrewarm : ContentProvider()'));
    expect(prewarm, contains('internal object SplashViews'));
    // Bounded wait when worker is nearly done inflating/measuring, never unbounded.
    expect(prewarm, contains('done.await(MEASURE_WAIT_MS, TimeUnit.MILLISECONDS)'));
    expect(
      File('$kotlinDir/SplashComponentFactory.kt').existsSync(),
      isTrue,
    );
    expect(File('$kotlinDir/SplashApplication.kt').existsSync(), isTrue);
    final activity = File('$kotlinDir/SplashActivity.kt').readAsStringSync();
    expect(activity, contains('SplashPrewarm.take(this)'));
    expect(activity, contains('initDeferredAppStartup()'));
    expect(activity, isNot(contains('private fun applyScaleTags')));

    const manifest = '''
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <application android:label="app">
        <activity android:name=".MainActivity" android:exported="true">
            <intent-filter>
                <action android:name="android.intent.action.MAIN"/>
                <category android:name="android.intent.category.LAUNCHER"/>
            </intent-filter>
        </activity>
    </application>
</manifest>
''';
    final updated = AndroidSplashGenerator.updateAndroidManifest(
      manifest,
      packageName: 'com.example.app',
      prewarm: true,
    );
    expect(updated, contains('android:name="com.example.app.SplashPrewarm"'));
    expect(
      updated,
      contains(r'android:authorities="${applicationId}.splash-prewarm"'),
    );
    final again = AndroidSplashGenerator.updateAndroidManifest(
      updated,
      packageName: 'com.example.app',
      prewarm: true,
    );
    expect('SplashPrewarm'.allMatches(again).length, 1);
    expect(
      AndroidSplashGenerator.updateAndroidManifest(
        updated,
        packageName: 'com.example.app',
      ),
      isNot(contains('SplashPrewarm')),
    );
    final componentManifest = AndroidSplashGenerator.updateAndroidManifest(
      manifest,
      packageName: 'com.example.app',
      prewarm: true,
      componentFactory: true,
      deferStartup: true,
    );
    expect(
      componentManifest,
      contains('android:name="com.example.app.SplashApplication"'),
    );
    expect(
      componentManifest,
      contains('android:appComponentFactory="com.example.app.SplashComponentFactory"'),
    );
    expect(
      componentManifest,
      contains('android:name="androidx.startup.InitializationProvider"'),
    );
    expect(
      AndroidSplashGenerator.revertAndroidManifest(componentManifest),
      isNot(contains('SplashComponentFactory')),
    );
    expect(
      AndroidSplashGenerator.revertAndroidManifest(componentManifest),
      isNot(contains('InitializationProvider')),
    );

    // Custom host Application falls back to ContentProvider prewarm instead of overwriting.
    const customAppManifest = '''
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <application android:name=".MyCustomApp" android:label="app">
        <activity android:name=".MainActivity" android:exported="true" />
    </application>
</manifest>
''';
    final fallbackManifest = AndroidSplashGenerator.updateAndroidManifest(
      customAppManifest,
      packageName: 'com.example.app',
      prewarm: true,
      componentFactory: true,
    );
    expect(fallbackManifest, contains('android:name=".MyCustomApp"'));
    expect(fallbackManifest, isNot(contains('SplashApplication')));
    expect(fallbackManifest, contains('com.example.app.SplashPrewarm'));
  });

  test('iOS hides splash on first Flutter frame natively', () {
    final swift = IosIrRenderer.buildSplashOverlaySwift(
      config: const SplashConfig(),
      ir: const SplashScreenIr(root: SizedBoxNode()),
      assets: _noAssets,
    );
    expect(swift, contains('setFlutterViewDidRenderCallback'));
    expect(swift, contains('window.addSubview(splash.view)'));
    expect(swift, isNot(contains('class SceneDelegate')));
    expect(swift, isNot(contains('FlutterEngine(name:')));
  });

  test(
      'Android splash theme is translucent by default, '
      'opaque with a launch color', () {
    final xml = AndroidSplashGenerator.buildSplashThemeXml(
      const SplashConfig(),
    );
    expect(
        xml, contains('<item name="android:windowIsTranslucent">true</item>'),);
    final opaque = AndroidSplashGenerator.buildSplashThemeXml(
      const SplashConfig(launchBackgroundHex: '#112233'),
    );
    expect(opaque,
        contains('<item name="android:windowIsTranslucent">false</item>'),);
    expect(opaque, contains('#112233'));
    expect(opaque, isNot(contains('windowDisablePreview')));
  });

  test('launch icon, icon background and branding go to the v31 theme', () {
    final xml = AndroidSplashGenerator.buildSplashThemeV31Xml(
      const SplashConfig(
        launchBackgroundHex: '#112233',
        launchIconPath: 'assets/icon.png',
        launchIconBackgroundHex: '#445566',
        launchBrandingPath: 'assets/brand.png',
      ),
    );
    expect(xml, contains('@drawable/splash_launch_icon'));
    expect(xml, contains('IconBackgroundColor">#445566'));
    expect(xml, contains('@drawable/splash_launch_branding'));
    expect(xml, contains('windowSplashScreenBackground">#112233'));
  });

  test('Android draws the splash before starting Flutter', () {
    final kt = _splashActivityFor('com.example.app.MainActivity');
    expect(kt, contains('startEngine(container)'));
    expect(kt, contains('content.post {'));
    expect(kt, contains('postFrameCallback'));
    expect(kt, isNot(contains('Thread {')));
    expect(
      kt.indexOf('setContentView('),
      lessThan(kt.indexOf('FlutterEngine(')),
    );
  });

  test('Android reveals Flutter on first frame, then hands off', () {
    final kt = _splashActivityFor('com.example.app.MainActivity');
    expect(kt, contains('view.addOnFirstFrameRenderedListener(uiListener)'));
    expect(kt, contains('.withEndAction { switchToTarget() }'));
    expect(kt, contains('overridePendingTransition(0, 0)'));
  });

  test('Android engine id follows the launcher activity', () {
    expect(
      _splashActivityFor('com.ryanheise.audioservice.AudioServiceActivity'),
      contains('ENGINE_ID = "audio_service_engine"'),
    );
    expect(
      _splashActivityFor('com.example.app.MainActivity'),
      contains('ENGINE_ID = "splash_engine"'),
    );
  });

  test('Android drops the overlay provider from older output', () {
    const manifest = '''
<application>
        <provider
            android:name="com.example.app.SplashOverlayInitializer"
            android:authorities="x.splash-overlay"
            android:exported="false" />
</application>
''';
    expect(
      AndroidSplashGenerator.removeOverlayProvider(manifest),
      isNot(contains('SplashOverlayInitializer')),
    );
  });

  test('iOS overlay is injected into AppDelegate keeping custom code', () {
    const custom = '''
import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    registerMyChannel()
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
''';
    const overlayV1 = '${IosIrRenderer.overlayBeginMarker}\nv1\n'
        '${IosIrRenderer.overlayEndMarker}\n';
    const overlayV2 = '${IosIrRenderer.overlayBeginMarker}\nv2\n'
        '${IosIrRenderer.overlayEndMarker}\n';
    final once = IosSplashGenerator.injectSplashOverlay(custom, overlayV1);
    expect(once, contains('registerMyChannel()'));
    expect(once, contains('-> Bool {\n    SplashOverlay.install()'));
    expect(once, contains('v1'));

    final twice = IosSplashGenerator.injectSplashOverlay(once, overlayV2);
    expect(twice, contains('v2'));
    expect(twice, isNot(contains('v1')));
    expect('SplashOverlay.install()'.allMatches(twice), hasLength(1));

    const legacy = 'class SceneDelegate {}\nclass SplashViewController {}';
    final fromLegacy = IosSplashGenerator.injectSplashOverlay(
      legacy,
      overlayV1,
    );
    expect(fromLegacy, isNot(contains('class SceneDelegate')));
    expect(fromLegacy, contains('SplashOverlay.install()'));
  });

  test('iOS Info.plist restores FlutterSceneDelegate from legacy output', () {
    const plist = r'''
<key>UIMainStoryboardFile</key>
<string>Main</string>
<key>UISceneDelegateClassName</key>
<string>$(PRODUCT_MODULE_NAME).SceneDelegate</string>
''';
    final out = IosSplashGenerator.revertLegacySceneDelegate(plist);
    expect(out, contains('<string>FlutterSceneDelegate</string>'));
    expect(out, contains('<key>UISceneStoryboardFile</key>'));
    expect(IosSplashGenerator.revertLegacySceneDelegate(out), out);
  });

  test(
      'android template pins progress when splash_preview_percent '
      'extra is set in debug', () {
    final kt = _splashActivityFor('com.example.app.MainActivity');
    expect(kt, contains('FLAG_DEBUGGABLE'));
    expect(kt, contains('getIntExtra("splash_preview_percent", -1)'));
    expect(kt, contains('isPreviewFrozen'));
    expect(
      kt,
      contains(
        'if (isPreviewFrozen || !flutterReady || '
        '!minDurationElapsed || hasTransitioned) return',
      ),
    );
  });

  test('ios template pins progress for -splashPreviewPercent in debug builds',
      () {
    final swift = IosIrRenderer.buildSplashOverlaySwift(
      config: const SplashConfig(),
      ir: const SplashScreenIr(root: SizedBoxNode()),
      assets: _noAssets,
    );
    expect(swift, contains('_isDebugAssertConfiguration()'));
    expect(
      swift,
      contains('UserDefaults.standard.object(forKey: "splashPreviewPercent")'),
    );
    expect(swift, contains('isPreviewFrozen'));
  });

  test('darkIr generates Android layout-night and iOS dark branching', () {
    final tmp = Directory.systemTemp.createTempSync('dark_native_');
    addTearDown(() => tmp.deleteSync(recursive: true));
    Directory('${tmp.path}/android/app/src/main/res/values')
        .createSync(recursive: true);
    Directory('${tmp.path}/ios/Runner/Base.lproj').createSync(recursive: true);
    Directory('${tmp.path}/ios/Runner/Assets.xcassets')
        .createSync(recursive: true);
    File('${tmp.path}/android/app/src/main/AndroidManifest.xml')
        .writeAsStringSync(
      '<manifest package="com.example.app"><application/></manifest>',
    );
    File('${tmp.path}/ios/Runner/AppDelegate.swift').writeAsStringSync(
      'import UIKit\nclass AppDelegate { '
      'func application() -> Bool { return true } }\n',
    );

    const lightIr = SplashScreenIr(
      root: DecoratedBoxNode(color: SplashColor(0xFFFFFFFF)),
    );
    const darkIr = SplashScreenIr(
      backgroundColor: SplashColor(0xFF0A0A0B),
      root: DecoratedBoxNode(color: SplashColor(0xFF0A0A0B)),
    );

    AndroidSplashGenerator.generateFromIr(
      projectRoot: tmp.path,
      config: const SplashConfig(androidPackageName: 'com.example.app'),
      ir: lightIr,
      darkIr: darkIr,
      assets: _noAssets,
    );
    final nightXml = File(
      '${tmp.path}/android/app/src/main/res/layout-night/activity_splash.xml',
    );
    expect(nightXml.existsSync(), isTrue);
    expect(nightXml.readAsStringSync(), contains('#FF0A0A0B'));

    IosSplashGenerator.generateFromIr(
      projectRoot: tmp.path,
      config: const SplashConfig(),
      ir: lightIr,
      darkIr: darkIr,
      assets: _noAssets,
    );
    final swift =
        File('${tmp.path}/ios/Runner/AppDelegate.swift').readAsStringSync();
    expect(swift, contains('userInterfaceStyle == .dark'));
    final colorset = File(
      '${tmp.path}/ios/Runner/Assets.xcassets/splash_bg.colorset/Contents.json',
    );
    expect(colorset.existsSync(), isTrue);
    expect(colorset.readAsStringSync(), contains('"luminosity"'));
    expect(colorset.readAsStringSync(), contains('"dark"'));
  });
}
