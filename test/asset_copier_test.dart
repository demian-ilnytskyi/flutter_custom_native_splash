import 'dart:io';

import 'package:flutter_custom_native_splash/src/asset_copier.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AssetCopier', () {
    late Directory tempRoot;

    setUp(() {
      tempRoot = Directory.systemTemp.createTempSync('asset_copier_');
      Directory('${tempRoot.path}/ios/Runner/Assets.xcassets')
          .createSync(recursive: true);
      Directory('${tempRoot.path}/android/app/src/main/res/drawable')
          .createSync(recursive: true);
      Directory('${tempRoot.path}/assets/images').createSync(recursive: true);
      Directory('${tempRoot.path}/assets/svg').createSync(recursive: true);

      File('${tempRoot.path}/assets/images/Welcome-Bg.jpg')
          .writeAsBytesSync([1, 2, 3, 4]);
      File('${tempRoot.path}/assets/images/logo.png')
          .writeAsBytesSync([5, 6, 7, 8]);
      File('${tempRoot.path}/assets/svg/tip.svg').writeAsStringSync('''
<svg width="24" height="24" viewBox="0 0 24 24" xmlns="http://www.w3.org/2000/svg">
  <path d="M12 2L2 22h20L12 2z" fill="#5985B5"/>
</svg>
''');
    });

    tearDown(() {
      if (tempRoot.existsSync()) tempRoot.deleteSync(recursive: true);
    });

    test('sanitizeAndroidName normalizes invalid characters', () {
      expect(
        AssetCopier.sanitizeAndroidName('assets/images/Welcome-Bg.jpg'),
        'splash_welcome_bg',
      );
      expect(
        AssetCopier.sanitizeAndroidName('assets/123-icon.png'),
        'splash_123_icon',
      );
    });

    test('copies raster and SVG assets and avoids name collisions', () {
      Directory('${tempRoot.path}/assets/alt').createSync(recursive: true);
      File('${tempRoot.path}/assets/alt/logo.png')
          .writeAsBytesSync([9, 10, 11]);
      final mapping = AssetCopier.copyAssets(
        projectRoot: tempRoot.path,
        assetPaths: {
          'assets/images/Welcome-Bg.jpg',
          'assets/images/logo.png',
          'assets/alt/logo.png',
          'assets/svg/tip.svg',
          'assets/images/missing.png',
        },
        includeIos: true,
        includeAndroid: true,
      );

      expect(mapping.iosNames['assets/images/Welcome-Bg.jpg'],
          'splash_welcome_bg',);
      expect(mapping.iosNames['assets/images/logo.png'], 'splash_logo');
      expect(mapping.iosNames['assets/alt/logo.png'], 'splash_logo_2');
      expect(mapping.iosNames['assets/svg/tip.svg'], 'splash_tip');
      expect(
          mapping.iosNames.containsKey('assets/images/missing.png'), isFalse,);

      expect(
        File(
          '${tempRoot.path}/ios/Runner/Assets.xcassets/splash_welcome_bg.imageset/splash_welcome_bg.jpg',
        ).existsSync(),
        isTrue,
      );
      expect(
        File(
          '${tempRoot.path}/ios/Runner/Assets.xcassets/splash_tip.imageset/splash_tip.svg',
        ).existsSync(),
        isTrue,
      );

      expect(
        File(
          '${tempRoot.path}/android/app/src/main/res/drawable-nodpi/splash_welcome_bg.jpg',
        ).existsSync(),
        isTrue,
      );
      final vectorXml = File(
        '${tempRoot.path}/android/app/src/main/res/drawable/splash_tip.xml',
      );
      expect(vectorXml.existsSync(), isTrue);
      expect(vectorXml.readAsStringSync(), contains('<vector'));
      expect(vectorXml.readAsStringSync(), contains('M12 2L2 22h20L12 2z'));
    });

    test('respects includeIos and includeAndroid false flags', () {
      final mapping = AssetCopier.copyAssets(
        projectRoot: tempRoot.path,
        assetPaths: {'assets/images/logo.png'},
        includeIos: false,
        includeAndroid: false,
      );
      expect(mapping.copiedFiles, isEmpty);
    });
  });
}
