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

  test('Android splash theme is translucent so no system starting window shows',
      () {
    final xml = AndroidSplashGenerator.buildSplashThemeXml(
      const SplashConfig(),
    );
    expect(xml, contains('<item name="android:windowIsTranslucent">true</item>'));
  });

  test('Android draws the splash before starting Flutter', () {
    final kt = _splashActivityFor('com.example.app.MainActivity');
    expect(kt, contains('content.post { startEngine(container) }'));
    expect(
      kt.indexOf('setContentView(container)'),
      lessThan(kt.indexOf('FlutterEngine(this)')),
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
    const plist = '''
<key>UIMainStoryboardFile</key>
<string>Main</string>
<key>UISceneDelegateClassName</key>
<string>\$(PRODUCT_MODULE_NAME).SceneDelegate</string>
''';
    final out = IosSplashGenerator.revertLegacySceneDelegate(plist);
    expect(out, contains('<string>FlutterSceneDelegate</string>'));
    expect(out, contains('<key>UISceneStoryboardFile</key>'));
    expect(IosSplashGenerator.revertLegacySceneDelegate(out), out);
  });
}
