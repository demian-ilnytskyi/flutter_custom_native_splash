import 'package:flutter_custom_native_splash/src/splash_ir.dart';
import 'package:flutter_custom_native_splash/src/yaml_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SplashColor', () {
    test('parses ARGB int and formats hex/RGBA', () {
      const color = SplashColor(0x52D9EDFF);
      expect(color.alpha, 0x52);
      expect(color.red, 0xD9);
      expect(color.green, 0xED);
      expect(color.blue, 0xFF);
      expect(color.toHexRgb(), '#D9EDFF');
      expect(color.toHexArgb(), '#52D9EDFF');
      expect(color.alphaFraction, closeTo(0x52 / 255.0, 0.0001));
    });

    test('fromHex parses 6-digit and 8-digit hex strings', () {
      expect(SplashColor.fromHex('#2563EB').value, 0xFF2563EB);
      expect(SplashColor.fromHex('80112233').value, 0x80112233);
      expect(() => SplashColor.fromHex('#123'), throwsArgumentError);
    });
  });

  group('SplashScreenIr & SimpleConfigBuilder', () {
    test('collectAssets finds all image and svg assets recursively', () {
      const ir = SplashScreenIr(
        root: StackNode(
          children: [
            ImageAssetNode(assetPath: 'assets/images/bg.jpg', fit: 'cover'),
            PaddingNode(
              padding: SplashEdgeInsets.all(16),
              child: ColumnNode(
                children: [
                  SvgAssetNode(assetPath: 'assets/svg/tip.svg'),
                  DecoratedBoxNode(
                    color: SplashColor(0xFFFFFFFF),
                    borderRadius: 16,
                    child: BlurNode(
                      sigmaX: 32,
                      sigmaY: 32,
                      child: ClipRRectNode(
                        borderRadius: 38,
                        child: CenterNode(
                          child: AlignNode(
                            child: ExpandedNode(
                              child: SafeAreaNode(
                                child: SizedBoxNode(
                                  width: 70,
                                  height: 70,
                                  child: RowNode(
                                    children: [
                                      PositionedNode(
                                        top: 10,
                                        child: TextNode(text: 'Hello'),
                                      ),
                                      ProgressBarNode(
                                        trackColor: SplashColor(0xFFD3E0EF),
                                        fillColor: SplashColor(0xFF5985B5),
                                        height: 6,
                                      ),
                                      PercentTextNode(),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );

      expect(ir.collectAssets(), {
        'assets/images/bg.jpg',
        'assets/svg/tip.svg',
      });
    });

    test('SimpleConfigBuilder builds IR from Mode 2 YAML config', () {
      const config = YamlSplashConfig(
        backgroundColorHex: '#1E293B',
        backgroundImage: 'assets/images/bg.png',
        icon: 'assets/images/logo.png',
        title: 'Piste Mapper',
        subtitle: 'Loading slopes...',
        progressTrackColorHex: '#334155',
        progressFillColorHex: '#38BDF8',
        percentTextColorHex: '#F8FAFC',
      );

      final ir = SimpleConfigBuilder.build(config);
      expect(ir.backgroundColor.value, 0xFF1E293B);
      expect(ir.collectAssets(), {
        'assets/images/bg.png',
        'assets/images/logo.png',
      });
      expect(ir.root, isA<StackNode>());
    });

    test('SimpleConfigBuilder supports minimal config without images', () {
      const config = YamlSplashConfig(
        showProgressBar: false,
        showPercentText: false,
      );
      final ir = SimpleConfigBuilder.build(config);
      expect(ir.collectAssets(), isEmpty);
      expect(ir.root, isA<StackNode>());
    });
  });
}
