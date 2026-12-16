import 'dart:io';

import 'package:flutter_custom_native_splash/src/asset_copier.dart';
import 'package:flutter_custom_native_splash/src/image_optimizer.dart';
import 'package:flutter_custom_native_splash/src/splash_ir.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

void main() {
  late Directory root;

  setUp(() {
    root = Directory.systemTemp.createTempSync('copier_opt_');
    Directory('${root.path}/assets').createSync();
    final image = img.Image(width: 1200, height: 1200);
    for (var y = 0; y < 1200; y++) {
      for (var x = 0; x < 1200; x++) {
        image.setPixelRgb(x, y, (x * 3) % 256, (y * 5) % 256, (x + y) % 256);
      }
    }
    File('${root.path}/assets/logo.png').writeAsBytesSync(img.encodePng(image));
  });
  tearDown(() => root.deleteSync(recursive: true));

  Map<String, double?> widthsFor(double? w) => SplashScreenIr(
        root: ImageAssetNode(assetPath: 'assets/logo.png', width: w),
      ).collectAssetWidths();

  int androidWidth() {
    final dir = Directory(
      '${root.path}/android/app/src/main/res/drawable-nodpi',
    );
    return img
        .decodeImage(dir.listSync().whereType<File>().first.readAsBytesSync())!
        .width;
  }

  int androidBytes() {
    final dir =
        Directory('${root.path}/android/app/src/main/res/drawable-nodpi');
    return dir.listSync().whereType<File>().first.lengthSync();
  }

  test('collectAssetWidths keeps the largest, null wins', () {
    const ir = SplashScreenIr(
      root: StackNode(children: [
        ImageAssetNode(assetPath: 'a.png', width: 40),
        ImageAssetNode(assetPath: 'a.png', width: 90),
        ImageAssetNode(assetPath: 'b.png', width: 10),
        ImageAssetNode(assetPath: 'b.png'),
      ],),
    );
    expect(ir.collectAssetWidths(), {'a.png': 90.0, 'b.png': null});
  });

  test('optimized output is smaller and has no duplicate resource names', () {
    AssetCopier.copyAssets(
      projectRoot: root.path,
      assetPaths: {'assets/logo.png'},
      includeIos: true,
      includeAndroid: true,
      imageOptimizer: const ImageOptimizerOptions(androidWebp: false),
      assetWidths: widthsFor(70),
    );
    expect(androidWidth(), 280);
    AssetCopier.copyAssets(
      projectRoot: root.path,
      assetPaths: {'assets/logo.png'},
      includeIos: true,
      includeAndroid: true,
      imageOptimizer: const ImageOptimizerOptions(androidWebp: false),
      assetWidths: widthsFor(70),
    );
    final dir =
        Directory('${root.path}/android/app/src/main/res/drawable-nodpi');
    expect(dir.listSync(), hasLength(1));
    final ios = Directory(
      '${root.path}/ios/Runner/Assets.xcassets/splash_logo.imageset',
    ).listSync().map((e) => e.path.split('/').last).toList();
    expect(ios, hasLength(2));
  });

  test('disabled optimizer copies originals untouched', () {
    final src = File('${root.path}/assets/logo.png').lengthSync();
    AssetCopier.copyAssets(
      projectRoot: root.path,
      assetPaths: {'assets/logo.png'},
      includeIos: false,
      includeAndroid: true,
      imageOptimizer: ImageOptimizerOptions.disabled,
      assetWidths: widthsFor(70),
    );
    expect(androidBytes(), src);
  });

  test('never touches source assets or unrelated project images', () {
    final other = File('${root.path}/assets/other.png')
      ..writeAsBytesSync(
          File('${root.path}/assets/logo.png').readAsBytesSync(),);
    final unrelated = File(
      '${root.path}/android/app/src/main/res/drawable-nodpi/ic_other.png',
    )
      ..createSync(recursive: true)
      ..writeAsBytesSync([1, 2, 3, 4]);
    final srcBefore = File('${root.path}/assets/logo.png').readAsBytesSync();
    final otherBefore = other.readAsBytesSync();

    AssetCopier.copyAssets(
      projectRoot: root.path,
      assetPaths: {'assets/logo.png'},
      includeIos: true,
      includeAndroid: true,
      imageOptimizer: const ImageOptimizerOptions(androidWebp: false),
      assetWidths: widthsFor(70),
    );

    expect(File('${root.path}/assets/logo.png').readAsBytesSync(), srcBefore);
    expect(other.readAsBytesSync(), otherBefore);
    expect(unrelated.readAsBytesSync(), [1, 2, 3, 4]);
  });

  test('blur placeholder is generated only when enabled', () {
    AssetCopier.copyAssets(
      projectRoot: root.path,
      assetPaths: {'assets/logo.png'},
      includeIos: true,
      includeAndroid: true,
      imageOptimizer: const ImageOptimizerOptions(androidWebp: false),
    );
    final nodpi = Directory(
      '${root.path}/android/app/src/main/res/drawable-nodpi',
    );
    expect(
      nodpi.listSync().where((e) => e.path.contains('_blur')),
      isEmpty,
    );

    final mapping = AssetCopier.copyAssets(
      projectRoot: root.path,
      assetPaths: {'assets/logo.png'},
      includeIos: true,
      includeAndroid: true,
      imageOptimizer: const ImageOptimizerOptions(
        androidWebp: false,
        blurPlaceholder: true,
        blurSize: 16,
      ),
    );
    expect(mapping.androidBlurDrawables['assets/logo.png'],
        '@drawable/splash_logo_blur',);
    expect(mapping.iosBlurNames['assets/logo.png'], 'splash_logo_blur');
    final blur = nodpi
        .listSync()
        .whereType<File>()
        .firstWhere((f) => f.path.contains('_blur'));
    expect(img.decodeImage(blur.readAsBytesSync())!.width, 16);
    expect(blur.lengthSync(), lessThan(2000));

    AssetCopier.copyAssets(
      projectRoot: root.path,
      assetPaths: {'assets/logo.png'},
      includeIos: true,
      includeAndroid: true,
      imageOptimizer: const ImageOptimizerOptions(androidWebp: false),
    );
    expect(
      nodpi.listSync().where((e) => e.path.contains('_blur')),
      isEmpty,
    );
    expect(
      Directory(
              '${root.path}/ios/Runner/Assets.xcassets/splash_logo_blur.imageset',)
          .existsSync(),
      isFalse,
    );
  });

  test('small images skip the blur placeholder', () {
    final tiny = img.Image(width: 80, height: 80);
    File('${root.path}/assets/tiny.png').writeAsBytesSync(img.encodePng(tiny));
    final mapping = AssetCopier.copyAssets(
      projectRoot: root.path,
      assetPaths: {'assets/tiny.png'},
      includeIos: true,
      includeAndroid: true,
      imageOptimizer: const ImageOptimizerOptions(blurPlaceholder: true),
    );
    expect(mapping.androidBlurDrawables, isEmpty);
  });
}
