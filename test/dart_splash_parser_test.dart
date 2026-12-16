import 'dart:io';

import 'package:flutter_custom_native_splash/src/android_ir_renderer.dart';
import 'package:flutter_custom_native_splash/src/asset_copier.dart';
import 'package:flutter_custom_native_splash/src/config.dart';
import 'package:flutter_custom_native_splash/src/dart_splash_parser.dart';
import 'package:flutter_custom_native_splash/src/splash_ir.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('splitEntry separates optional widget name', () {
    expect(DartSplashParser.splitEntry('lib/a.dart').widget, isNull);
    final r = DartSplashParser.splitEntry('lib/a.dart:MySplash');
    expect(r.path, 'lib/a.dart');
    expect(r.widget, 'MySplash');
  });

  group('DartSplashParser', () {
    late Directory projectDir;

    setUp(() {
      projectDir = Directory.systemTemp.createTempSync('dart_splash_parser_');
      File('${projectDir.path}/pubspec.yaml').writeAsStringSync('''
name: piste_mapper_flutter
environment:
  sdk: ">=3.0.0 <4.0.0"
''');
      Directory('${projectDir.path}/assets/translations')
          .createSync(recursive: true);
      File('${projectDir.path}/assets/translations/en.json').writeAsStringSync(
        '''
{
  "app_name": "Piste Mapper",
  "splash_page": {
    "subtitle": "Your ski companion",
    "tip": "Download offline maps before hitting the slopes."
  }
}
''',
      );
      Directory('${projectDir.path}/lib/config').createSync(recursive: true);
      Directory('${projectDir.path}/lib/widgets').createSync(recursive: true);
      Directory('${projectDir.path}/lib/pages/splash_page')
          .createSync(recursive: true);

      File('${projectDir.path}/lib/config/app_text_styles.dart')
          .writeAsStringSync('''
class AppTextStyles {
  static const String fontFamily = 'PlusJakartaSans';
}
''');
      File('${projectDir.path}/lib/config/flavor_config.dart')
          .writeAsStringSync('''
enum Flavor { standard, varsity }
class FlavorConfig {
  static const Flavor currentFlavor = Flavor.standard;
  static const bool isMultiResort = false;
  static const String splashTitle = 'Val Thorens';
}
''');
      File('${projectDir.path}/lib/widgets/background_image.dart')
          .writeAsStringSync('''
import 'package:flutter/material.dart';
class BackgroundImage extends StatelessWidget {
  const BackgroundImage({required this.child, super.key});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset('assets/images/bg.jpg', fit: BoxFit.cover),
        child,
      ],
    );
  }
}
''');
      File('${projectDir.path}/lib/widgets/logo.dart').writeAsStringSync('''
import 'package:flutter/material.dart';
class Logo extends StatelessWidget {
  const Logo({this.width = 64, this.height = 64, super.key});
  final double width;
  final double height;
  @override
  Widget build(BuildContext context) {
    return Image.asset('assets/images/logo.png', width: width, height: height);
  }
}
''');
    });

    tearDown(() {
      if (projectDir.existsSync()) {
        projectDir.deleteSync(recursive: true);
      }
    });

    test('parses pistemapper-style splash_page with imports, blur, and .tr()',
        () {
      const splashPath = 'lib/pages/splash_page/splash_page.dart';
      File('${projectDir.path}/$splashPath').writeAsStringSync('''
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:piste_mapper_flutter/config/flavor_config.dart';
import 'package:piste_mapper_flutter/widgets/background_image.dart';
import 'package:piste_mapper_flutter/widgets/logo.dart';

class SplashPage extends StatelessWidget {
  const SplashPage({super.key});
  @override
  Widget build(BuildContext context) => const _SplashPageView();
}

class _SplashPageView extends StatelessWidget {
  const _SplashPageView();
  @override
  Widget build(BuildContext context) {
    return BlocListener(
      child: BackgroundImage(
        child: SafeArea(
          child: Scaffold(
            backgroundColor: Colors.transparent,
            body: _SplashBody(),
          ),
        ),
      ),
    );
  }
}

class _SplashBody extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    const double cardRadius = 38;
    return Column(
      children: [
        SizedBox(height: 48.h),
        Expanded(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(cardRadius),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 32.34, sigmaY: 32.34),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: const Color(0x52D9EDFF),
                      borderRadius: BorderRadius.circular(38.r),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Logo(width: 70, height: 70),
                        Text(
                          FlavorConfig.splashTitle,
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF1A1A1A),
                          ),
                        ),
                        Text(
                          'splash_page.subtitle'.tr(),
                          style: const TextStyle(
                            fontSize: 18,
                            color: Color(0xFF4D4D4D),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 43),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: const Color(0xFFD3E0EF),
                              borderRadius: BorderRadius.circular(100.r),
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
                                      borderRadius:
                                          BorderRadius.circular(100.r),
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
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16.sp),
            ),
            child: Row(
              children: [
                SvgPicture.asset('assets/svg/tip.svg'),
                Expanded(
                  child: Text('splash_page.tip'.tr()),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
''');

      final ir = DartSplashParser.parseFile(
        projectRoot: projectDir.path,
        filePath: splashPath,
      );

      expect(ir.collectAssets(), {
        'assets/images/bg.jpg',
        'assets/images/logo.png',
        'assets/svg/tip.svg',
      });

      final allNodes = _flatten(ir.root);
      expect(allNodes.whereType<PaddingNode>().first.padding.left, 40);
      expect(allNodes.whereType<BlurNode>().single.sigmaX, 32.34);
      expect(
        allNodes.whereType<TextNode>().map((t) => t.text),
        containsAll([
          'Val Thorens',
          'Your ski companion',
          'Download offline maps before hitting the slopes.',
        ]),
      );
      final bar = allNodes.whereType<ProgressBarNode>().single;
      expect(bar.trackColor.value, 0xFFD3E0EF);
      expect(bar.fillColor.value, 0xFF5985B5);
      expect(bar.height, 6);
    });

    test('parses Stack/Positioned with MediaQuery arithmetic and cyclic import',
        () {
      const splashPath = 'lib/pages/splash_page/varsity.dart';
      File('${projectDir.path}/lib/pages/splash_page/a.dart').writeAsStringSync(
        "import 'varsity.dart'; const double extraPad = 30;",
      );
      File('${projectDir.path}/$splashPath').writeAsStringSync('''
import 'package:flutter/material.dart';
import 'package:piste_mapper_flutter/config/app_text_styles.dart';
import 'a.dart';

class VarsitySplash extends StatelessWidget {
  const VarsitySplash({super.key});
  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);
    final size = MediaQuery.sizeOf(context);
    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned(
          top: padding.top + extraPad,
          left: 0,
          right: 0,
          child: Text(
            'OXFORD & CAMBRIDGE',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: AppTextStyles.fontFamily,
              fontSize: 15.sp,
              fontWeight: FontWeight.w600,
              color: const Color(0xFFE8BB53),
            ),
          ),
        ),
        Positioned(
          top: size.height * 0.665 - 29,
          left: 0,
          right: 0,
          child: const Text('VAL THORENS'),
        ),
        Positioned(
          bottom: padding.bottom + 40,
          left: 48.w,
          right: 48.w,
          child: const LinearProgressIndicator(),
        ),
      ],
    );
  }
}
''');

      final ir = DartSplashParser.parseFile(
        projectRoot: projectDir.path,
        filePath: splashPath,
      );
      final positioned = _flatten(ir.root).whereType<PositionedNode>().toList();
      expect(positioned.length, 3);
      expect(positioned[0].usesSafeTop, isTrue);
      expect(positioned[0].top, 30);
      expect(positioned[1].topRelativeToHeight, closeTo(0.665, 0.001));
      expect(positioned[1].topOffset, -29);
      expect(positioned[2].usesSafeBottom, isTrue);
      expect(positioned[2].bottom, 40);
      expect(
        _flatten(ir.root).whereType<TextNode>().first.style.fontFamily,
        'PlusJakartaSans',
      );
      expect(_flatten(ir.root).whereType<ProgressBarNode>().length, 1);
    });

    test('inherits app theme bodyMedium height inside Scaffold', () {
      const splashPath = 'lib/pages/splash_page/theme_height_splash.dart';
      File('${projectDir.path}/lib/config/app_theme_varsity.dart')
          .writeAsStringSync('''
import 'package:flutter/material.dart';
import 'package:piste_mapper_flutter/config/app_text_styles.dart';

ThemeData varsityTheme() => ThemeData(
      textTheme: TextTheme(
        bodyLarge: AppTextStyles.bodyLarge,
        bodyMedium: AppTextStyles.bodyMedium,
      ),
    );
''');
      File('${projectDir.path}/lib/config/app_text_styles.dart')
          .writeAsStringSync('''
import 'package:flutter/material.dart';

class AppTextStyles {
  static final bodyLarge = TextStyle(
    fontSize: 15.0,
    height: 22.0 / 15.0,
  );

  static final bodyMedium = bodyLarge.copyWith(
    fontSize: 14.0,
    height: 16.0 / 14.0,
  );
}
''');
      File('${projectDir.path}/$splashPath').writeAsStringSync('''
import 'package:flutter/material.dart';

class ThemeHeightSplash extends StatelessWidget {
  const ThemeHeightSplash({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(
        body: Column(
          children: [
            Text('A', style: TextStyle(fontSize: 26)),
            Text('B', style: TextStyle(fontSize: 16, height: 1.5)),
          ],
        ),
      );
}
''');
      final ir = DartSplashParser.parseFile(
        projectRoot: projectDir.path,
        filePath: splashPath,
      );
      final texts = _flatten(ir.root).whereType<TextNode>().toList();
      expect(texts[0].style.height, closeTo(16 / 14, 1e-6));
      expect(texts[1].style.height, 1.5);
    });

    test('no theme file keeps text height unset', () {
      const splashPath = 'lib/pages/splash_page/plain_height_splash.dart';
      File('${projectDir.path}/$splashPath').writeAsStringSync('''
import 'package:flutter/material.dart';

class PlainHeightSplash extends StatelessWidget {
  const PlainHeightSplash({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(
        body: Text('A', style: TextStyle(fontSize: 26)),
      );
}
''');
      final ir = DartSplashParser.parseFile(
        projectRoot: projectDir.path,
        filePath: splashPath,
      );
      expect(
          _flatten(ir.root).whereType<TextNode>().first.style.height, isNull,);
    });

    test('skips SplashIgnore subtrees', () {
      const splashPath = 'lib/pages/splash_page/ignore_splash.dart';
      File('${projectDir.path}/$splashPath').writeAsStringSync('''
import 'package:flutter/material.dart';

class IgnoreSplash extends StatelessWidget {
  const IgnoreSplash({super.key});
  @override
  Widget build(BuildContext context) => Column(
        children: [
          const Text('Keep'),
          SplashIgnore(child: const Text('Drop')),
          const SplashIgnore(child: Text('Drop2')),
        ],
      );
}
''');
      final ir = DartSplashParser.parseFile(
        projectRoot: projectDir.path,
        filePath: splashPath,
      );
      final column = ir.root as ColumnNode;
      expect(column.children, hasLength(1));
      expect(
        DartSplashParser.parseFile(
          projectRoot: projectDir.path,
          filePath: splashPath,
        ).collectAssets(),
        isEmpty,
      );

      File('${projectDir.path}/$splashPath').writeAsStringSync('''
import 'package:flutter/material.dart';

class IgnoreSplash extends StatelessWidget {
  const IgnoreSplash({super.key});
  @override
  Widget build(BuildContext context) =>
      const SplashIgnore(child: Text('Drop'));
}
''');
      final single = DartSplashParser.parseFile(
        projectRoot: projectDir.path,
        filePath: splashPath,
      );
      expect(single.root, isA<SizedBoxNode>());
    });

    test('throws StateError when file or widget class is missing', () {
      expect(
        () => DartSplashParser.parseFile(
          projectRoot: projectDir.path,
          filePath: 'lib/missing.dart',
        ),
        throwsStateError,
      );

      File('${projectDir.path}/lib/empty.dart')
          .writeAsStringSync('const x = 1;');
      expect(
        () => DartSplashParser.parseFile(
          projectRoot: projectDir.path,
          filePath: 'lib/empty.dart',
        ),
        throwsStateError,
      );
    });

    test(
      'supports StatefulWidget, Scaffold bg, conditionals, spreads, and math',
      () {
        const splashPath = 'lib/pages/splash_page/stateful_splash.dart';
        File('${projectDir.path}/$splashPath').writeAsStringSync('''
import 'package:flutter/material.dart';

const bool showSub = false;
const double padVal = 10 + 6 - 2 * 1 / 1;

class MyStatefulSplash extends StatefulWidget {
  const MyStatefulSplash({super.key});
  @override
  State<MyStatefulSplash> createState() => _MyStatefulSplashState();
}

class _MyStatefulSplashState extends State<MyStatefulSplash> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF112233),
      body: Align(
        child: Container(
          color: Colors.black,
          padding: EdgeInsets.all(padVal),
          child: Column(
            children: [
              const Spacer(flex: 2),
              if (showSub == true)
                const Text('Hidden')
              else ...[
                Text('missing.translation.key'.tr()),
                showSub ? const Text('No') : const Text('Yes'),
              ],
              Padding(),
            ],
          ),
        ),
      ),
    );
  }
}
''');
        final ir = DartSplashParser.parseFile(
          projectRoot: projectDir.path,
          filePath: '${projectDir.path}/$splashPath',
        );
        expect(ir.backgroundColor.value, 0xFF112233);
        final texts =
            _flatten(ir.root).whereType<TextNode>().map((t) => t.text);
        expect(texts, containsAll(['missing.translation.key', 'Yes']));
        expect(texts, isNot(contains('Hidden')));
      },
    );

    test('covers fallback translation json, defaults, Positioned, and wrappers',
        () {
      Directory('${projectDir.path}/assets/translations')
          .deleteSync(recursive: true);
      Directory('${projectDir.path}/assets/l10n').createSync(recursive: true);
      File('${projectDir.path}/assets/l10n/uk.json')
          .writeAsStringSync('{"hi": "Héllo"}');

      const splashPath = 'lib/pages/splash_page/extra.dart';
      File('${projectDir.path}/$splashPath').writeAsStringSync('''
import 'package:flutter/material.dart';
import 'package:piste_mapper_flutter/widgets/logo.dart';

class ExtraSplash extends StatelessWidget {
  const ExtraSplash({super.key});
  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);
    return Stack(
      children: [
        const Logo(),
        Positioned(
          top: 12,
          bottom: 14,
          child: CustomWrapper(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: DecoratedBox(
                decoration: const BoxDecoration(color: Color(0xFF112233)),
                child: Column(
                  children: [
                    if (true) Text('hi'.tr(), style: const TextStyle(height: 1.2)),
                    const Expanded(flex: 2, child: SizedBox(width: 50)),
                    SvgPicture.asset('assets/svg/tip.svg', width: 20, height: 20),
                  ],
                ),
              ),
            ),
          ),
        ),
        Positioned(
          top: padding.top - 4,
          child: SizedBox(
            height: -5 + 15,
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: DecoratedBox(
                child: SizedBox(
                  height: 6,
                  child: TweenAnimationBuilder<double>(),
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
      final ir = DartSplashParser.parseFile(
        projectRoot: projectDir.path,
        filePath: splashPath,
      );
      final texts = _flatten(ir.root).whereType<TextNode>().map((t) => t.text);
      expect(texts, contains('Héllo'));
    });
    test(
      'parses flavor, static getters, switch, interpolation, DecorationImage',
      () {
        File('${projectDir.path}/lib/config/flavor_config.dart')
            .writeAsStringSync('''
enum Flavor { general, varsity }
class FlavorConfig {
  static Flavor get currentFlavor => Flavor.general;
  static bool get isMultiResort => currentFlavor == Flavor.general;
  static String get splashTitle => switch (currentFlavor) {
    Flavor.varsity => 'Varsity',
    _ => 'Default',
  };
}
''');
        File('${projectDir.path}/lib/widgets/background_image.dart')
            .writeAsStringSync(r'''
import 'package:flutter/material.dart';
import 'package:piste_mapper_flutter/config/flavor_config.dart';

class BackgroundImage extends StatelessWidget {
  const BackgroundImage({required this.child, super.key});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage(
            FlavorConfig.isMultiResort
                ? 'assets/images/bg-general.png'
                : 'assets/images/bg-${FlavorConfig.currentFlavor.name}.png',
          ),
          fit: BoxFit.cover,
        ),
      ),
      child: child,
    );
  }
}
''');
        const splashPath = 'lib/pages/splash_page/flavor_splash.dart';
        File('${projectDir.path}/$splashPath').writeAsStringSync('''
import 'package:flutter/material.dart';
import 'package:piste_mapper_flutter/config/flavor_config.dart';
import 'package:piste_mapper_flutter/widgets/background_image.dart';

class FlavorSplash extends StatelessWidget {
  const FlavorSplash({super.key});
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            image: DecorationImage(image: AssetImage('assets/images/const_bg.png')),
          ),
        ),
        const DecoratedBox(decoration: BoxDecoration(image: null)),
        BackgroundImage(
          child: Text(FlavorConfig.splashTitle),
        ),
      ],
    );
  }
}
''');
        final ir = DartSplashParser.parseFile(
          projectRoot: projectDir.path,
          filePath: splashPath,
          flavor: 'varsity',
        );
        expect(ir.collectAssets(), {
          'assets/images/const_bg.png',
          'assets/images/bg-varsity.png',
        });
      },
    );
    test('handles ?? operator and AndroidIR Expanded in Column and Row', () {
      final splashPath = '${projectDir.path}/lib/null_coalesce_splash.dart';
      File(splashPath)
        ..createSync(recursive: true)
        ..writeAsStringSync('''
import 'package:flutter/material.dart';
class _Body extends StatelessWidget {
  static String? maybeTitle;
  @override
  Widget build(BuildContext context) {
    final t = maybeTitle ?? 'Fallback Title';
    return Column(
      children: [
        const Spacer(),
        Expanded(child: Text(t)),
        Row(
          children: [
            const Spacer(),
            Expanded(child: Text('Right')),
          ],
        ),
      ],
    );
  }
}
''');
      final ir = DartSplashParser.parseFile(
        projectRoot: projectDir.path,
        filePath: splashPath,
      );
      expect(
        _flatten(ir.root).whereType<TextNode>().first.text,
        'Fallback Title',
      );
      final mainDir = '${projectDir.path}/android/app/src/main';
      final kotlinDir = '$mainDir/kotlin/com/example/app';
      Directory(kotlinDir).createSync(recursive: true);
      AndroidIrRenderer.writeFiles(
        mainDirPath: mainDir,
        kotlinDirPath: kotlinDir,
        packageName: 'com.example.app',
        targetActivity: 'MainActivity',
        config: const SplashConfig(),
        ir: ir,
        assets: const AssetMapping(
          androidDrawables: {},
          iosNames: {},
          copiedFiles: [],
        ),
      );
      final xml = File(
        '$mainDir/res/layout/activity_splash.xml',
      ).readAsStringSync();
      expect(xml, contains('android:layout_height="0dp"'));
      expect(xml, contains('android:layout_width="0dp"'));
      expect(xml, contains('android:layout_weight="1"'));
    });

    test(
        'smartly parses ValueListenableBuilder, LinearProgressIndicator, '
        'FractionallySizedBox, and PercentTextNode', () {
      final splashPath = '${projectDir.path}/lib/smart_loading_splash.dart';
      File(splashPath)
        ..createSync(recursive: true)
        ..writeAsStringSync(r'''
import 'package:flutter/material.dart';
class SmartSplash extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ValueListenableBuilder<int>(
          valueListenable: FlutterCustomNativeSplash.percent,
          builder: (context, percent, _) {
            return Column(
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: const Color(0xFF112233),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: FractionallySizedBox(
                    widthFactor: percent / 100,
                    child: const DecoratedBox(
                      decoration: BoxDecoration(color: Color(0xFF445566)),
                    ),
                  ),
                ),
                Text(
                  '$percent%',
                  style: const TextStyle(fontSize: 18, color: Color(0xFFFFFFFF)),
                ),
              ],
            );
          },
        ),
        LinearProgressIndicator(
          value: 0.5,
          backgroundColor: const Color(0xFFAAAAAA),
          color: const Color(0xFFBBBBBB),
          minHeight: 8,
          borderRadius: BorderRadius.circular(4),
        ),
      ],
    );
  }
}
''');
      final ir = DartSplashParser.parseFile(
        projectRoot: projectDir.path,
        filePath: splashPath,
      );
      final nodes = _flatten(ir.root);
      final bars = nodes.whereType<ProgressBarNode>().toList();
      expect(bars, hasLength(2));
      expect(bars[0].trackColor.value, 0xFF112233);
      expect(bars[0].fillColor.value, 0xFF445566);
      expect(bars[0].borderRadius, 12);
      expect(bars[1].trackColor.value, 0xFFAAAAAA);
      expect(bars[1].fillColor.value, 0xFFBBBBBB);
      expect(bars[1].height, 8);
      expect(bars[1].borderRadius, 4);
      final pct = nodes.whereType<PercentTextNode>().single;
      expect(pct.fontSize, 18);
      expect(pct.color.value, 0xFFFFFFFF);
    });

    test('traces arbitrary constructor parameter to loader and percent text',
        () {
      final splashPath = '${projectDir.path}/lib/param_splash.dart';
      File(splashPath)
        ..createSync(recursive: true)
        ..writeAsStringSync(r'''
import 'package:flutter/material.dart';
class ParamSplash extends StatelessWidget {
  const ParamSplash({
    super.key,
    @splash this.ratio = 0,
    this.label = 'Booting',
  });
  final double ratio;
  final String label;

  @override
  Widget build(BuildContext context) {
    final pct = (ratio * 100).round();
    return Column(
      children: [
        Text(label),
        DecoratedBox(
          decoration: const BoxDecoration(color: Color(0xFF222222)),
          child: Container(
            width: 240 * ratio,
            height: 10,
            color: const Color(0xFF00FF00),
          ),
        ),
        SizedBox(width: 120 * ratio, height: 6),
        ValueListenableBuilder<int>(
          valueListenable: dummy,
          builder: (context, v, _) {
            final p = v;
            return Text('$p%');
          },
        ),
        Text(
          'Loading $pct%',
          style: const TextStyle(fontSize: 16, color: Color(0xFFEEEEEE)),
        ),
        Text('${AppState.percent}%'),
      ],
    );
  }
}
''');
      final ir = DartSplashParser.parseFile(
        projectRoot: projectDir.path,
        filePath: splashPath,
      );
      final nodes = _flatten(ir.root);
      final bars = nodes.whereType<ProgressBarNode>().toList();
      expect(bars, hasLength(2));
      expect(bars[0].trackColor.value, 0xFF222222);
      expect(bars[0].fillColor.value, 0xFF00FF00);
      expect(bars[0].height, 10);
      expect(bars[1].height, 6);
      expect(nodes.whereType<PercentTextNode>(), hasLength(3));
      final pct = nodes.whereType<PercentTextNode>().elementAt(1);
      expect(pct.fontSize, 16);
      expect(pct.color.value, 0xFFEEEEEE);
    });

    test('parses themed_splash for light and dark brightness', () {
      final lightIr = DartSplashParser.parseFile(
        projectRoot: '.',
        filePath: 'test/fixtures/themed_splash.dart',
      );
      final darkIr = DartSplashParser.parseFile(
        projectRoot: '.',
        filePath: 'test/fixtures/themed_splash.dart',
        brightness: Brightness.dark,
      );
      expect(lightIr.backgroundColor.value, 0xFFFFFFFF);
      expect(darkIr.backgroundColor.value, 0xFF0A0A0B);
      final lightText = _flatten(lightIr.root).whereType<TextNode>().first;
      final darkText = _flatten(darkIr.root).whereType<TextNode>().first;
      expect(lightText.style.color.value, 0xFF111827);
      expect(darkText.style.color.value, 0xFF111827);
    });

    test('resolves planner darkTheme() and beneficial AppColors.darkTheme', () {
      final dir = Directory.systemTemp.createTempSync('theme_patterns_');
      addTearDown(() => dir.deleteSync(recursive: true));
      File('${dir.path}/pubspec.yaml').writeAsStringSync('name: theme_app\n');
      Directory('${dir.path}/lib/theme').createSync(recursive: true);

      File('${dir.path}/lib/theme/app_theme.dart').writeAsStringSync('''
import 'package:flutter/material.dart';
class AppThemeExtension {
  const AppThemeExtension({required this.surface, required this.textPrimary});
  final Color surface;
  final Color textPrimary;
}
ThemeData lightTheme() => ThemeData(
  extensions: const [
    AppThemeExtension(surface: Color(0xFFF5F5F5), textPrimary: Color(0xFF111111)),
  ],
);
ThemeData darkTheme() => ThemeData(
  extensions: const [
    AppThemeExtension(surface: Color(0xFF1A1A1A), textPrimary: Color(0xFFEEEEEE)),
  ],
);
''');

      File('${dir.path}/lib/theme/app_colors.dart').writeAsStringSync('''
import 'package:flutter/material.dart';
class CustomTheme {
  const CustomTheme({required this.accentBG1, required this.textText1Inverse});
  final Color accentBG1;
  final Color textText1Inverse;
}
abstract class AppColors {
  static const lightTheme = CustomTheme(
    accentBG1: Color(0xFFFFFFFF),
    textText1Inverse: Color(0xFF000000),
  );
  static const darkTheme = CustomTheme(
    accentBG1: Color(0xFF0A0A0B),
    textText1Inverse: Color(0xFFFFFFFF),
  );
}
''');

      File('${dir.path}/lib/planner_page.dart').writeAsStringSync('''
import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
class PlannerPage extends StatelessWidget {
  const PlannerPage({super.key});
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).extension<AppThemeExtension>()!;
    return Scaffold(
      backgroundColor: t.surface,
      body: Text('Hi', style: TextStyle(color: t.textPrimary)),
    );
  }
}
''');

      File('${dir.path}/lib/beneficial_page.dart').writeAsStringSync('''
import 'package:flutter/material.dart';
import 'theme/app_colors.dart';
class BeneficialPage extends StatelessWidget {
  const BeneficialPage({super.key});
  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).brightness == Brightness.dark
        ? AppColors.darkTheme
        : AppColors.lightTheme;
    return Scaffold(
      backgroundColor: c.accentBG1,
      body: Text('Hi', style: TextStyle(color: c.textText1Inverse)),
    );
  }
}
''');

      final pLight = DartSplashParser.parseFile(
        projectRoot: dir.path,
        filePath: 'lib/planner_page.dart',
      );
      final pDark = DartSplashParser.parseFile(
        projectRoot: dir.path,
        filePath: 'lib/planner_page.dart',
        brightness: Brightness.dark,
      );
      expect(pLight.backgroundColor.value, 0xFFF5F5F5);
      expect(pDark.backgroundColor.value, 0xFF1A1A1A);

      final bLight = DartSplashParser.parseFile(
        projectRoot: dir.path,
        filePath: 'lib/beneficial_page.dart',
      );
      final bDark = DartSplashParser.parseFile(
        projectRoot: dir.path,
        filePath: 'lib/beneficial_page.dart',
        brightness: Brightness.dark,
      );
      expect(bLight.backgroundColor.value, 0xFFFFFFFF);
      expect(bDark.backgroundColor.value, 0xFF0A0A0B);
    });
  });
}

List<SplashNode> _flatten(SplashNode root) {
  final out = <SplashNode>[root];
  switch (root) {
    case StackNode(:final children):
    case ColumnNode(:final children):
    case RowNode(:final children):
      for (final c in children) {
        out.addAll(_flatten(c));
      }
    case PositionedNode(:final child):
      out.addAll(_flatten(child));
    case CenterNode(:final child):
    case AlignNode(:final child):
    case PaddingNode(:final child):
    case ExpandedNode(:final child):
    case SafeAreaNode(:final child):
    case DecoratedBoxNode(:final child):
    case ClipRRectNode(:final child):
    case BlurNode(:final child):
    case SizedBoxNode(:final child):
      if (child != null) out.addAll(_flatten(child));
    case TextNode():
    case ImageAssetNode():
    case SvgAssetNode():
    case ProgressBarNode():
    case PercentTextNode():
      break;
  }
  return out;
}
