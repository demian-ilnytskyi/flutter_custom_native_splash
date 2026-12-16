import 'dart:io';

import 'package:flutter_custom_native_splash/src/yaml_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('YamlSplashConfig', () {
    test('parses Mode 1 flutter_splash with ios/android toggles', () {
      const yaml = '''
flutter_custom_native_splash:
  ios: true
  android: false
  flutter_splash: lib/pages/splash_page/splash_page.dart
  channel_name: com.example.app/splash
  min_duration_ms: 1500
  max_timeout_ms: 9000
  progress_anim_ms: 300
''';
      final config = YamlSplashConfig.fromYamlString(yaml);
      expect(config.ios, isTrue);
      expect(config.android, isFalse);
      expect(
        config.flutterSplashPath,
        'lib/pages/splash_page/splash_page.dart',
      );
      expect(config.channelName, 'com.example.app/splash');
      expect(config.minDurationMs, 1500);
      expect(config.maxTimeoutMs, 9000);
      expect(config.progressAnimMs, 300);
    });

    test('parses Mode 2 simple fields and top-level keys without wrapper', () {
      const yaml = '''
ios: false
android: true
background_color: "#111827"
background_image: assets/images/bg.jpg
icon: assets/images/logo.png
title: My App
subtitle: Loading data...
progress_bar: false
percent_text: false
progress_track_color: "#374151"
progress_fill_color: "#60A5FA"
percent_text_color: "#F9FAFB"
''';
      final config = YamlSplashConfig.fromYamlString(yaml);
      expect(config.ios, isFalse);
      expect(config.android, isTrue);
      expect(config.flutterSplashPath, isNull);
      expect(config.backgroundColorHex, '#111827');
      expect(config.backgroundImage, 'assets/images/bg.jpg');
      expect(config.icon, 'assets/images/logo.png');
      expect(config.title, 'My App');
      expect(config.subtitle, 'Loading data...');
      expect(config.showProgressBar, isFalse);
      expect(config.showPercentText, isFalse);
      expect(config.progressTrackColorHex, '#374151');
      expect(config.progressFillColorHex, '#60A5FA');
      expect(config.percentTextColorHex, '#F9FAFB');
    });

    test('loadFromProject reads flutter_custom_native_splash.yaml', () {
      final dir = Directory.systemTemp.createTempSync('yaml_cfg_');
      addTearDown(() => dir.deleteSync(recursive: true));

      expect(
        () => YamlSplashConfig.loadFromProject(dir.path),
        throwsStateError,
      );

      File('${dir.path}/flutter_custom_native_splash.yaml').writeAsStringSync(
        'flutter_splash: lib/splash.dart\n',
      );
      final loaded = YamlSplashConfig.loadFromProject(dir.path);
      expect(loaded.flutterSplashPath, 'lib/splash.dart');
      expect(loaded.ios, isTrue);
      expect(loaded.android, isTrue);
    });

    test('fromYamlString throws FormatException on non-map root', () {
      expect(
        () => YamlSplashConfig.fromYamlString('- item1\n- item2\n'),
        throwsFormatException,
      );
    });

    test('supports timeout_ms and min_time_ms aliases with defaults', () {
      const yaml = '''
min_time_ms: 500
timeout_ms: 60000
''';
      final config = YamlSplashConfig.fromYamlString(yaml);
      expect(config.minDurationMs, 500);
      expect(config.maxTimeoutMs, 60000);
    });

    test('parses flavors as list or map', () {
      final listCfg = YamlSplashConfig.fromYamlString('''
flavors:
  - general
  - varsity
''');
      expect(listCfg.flavors, {'general': 'general', 'varsity': 'varsity'});

      final mapCfg = YamlSplashConfig.fromYamlString('''
flavors:
  default: general
  varsity: varsity
''');
      expect(mapCfg.flavors, {'default': 'general', 'varsity': 'varsity'});
      expect(mapCfg.percentParam, 'progress');

      final p1 = YamlSplashConfig.fromYamlString('percent_param: progress\n');
      expect(p1.percentParam, 'progress');
      final p2 =
          YamlSplashConfig.fromYamlString('loading_percent: loadRatio\n');
      expect(p2.percentParam, 'loadRatio');
    });

    test('supports per-flavor map overrides and per-flavor yaml files', () {
      final cfg = YamlSplashConfig.fromYamlString('''
max_timeout_ms: 45000
background_color: "#111111"
flavors:
  default: general
  varsity:
    flavor: varsity
    max_timeout_ms: 15000
    title: Varsity
''');
      expect(cfg.flavorConfigs['default']!.flavor, 'general');
      expect(cfg.flavorConfigs['default']!.maxTimeoutMs, 45000);
      expect(cfg.flavorConfigs['default']!.backgroundColorHex, '#111111');
      expect(cfg.flavorConfigs['varsity']!.flavor, 'varsity');
      expect(cfg.flavorConfigs['varsity']!.maxTimeoutMs, 15000);
      expect(cfg.flavorConfigs['varsity']!.backgroundColorHex, '#111111');
      expect(cfg.flavorConfigs['varsity']!.title, 'Varsity');

      final dir = Directory.systemTemp.createTempSync('flavor_files_');
      addTearDown(() => dir.deleteSync(recursive: true));
      File('${dir.path}/flutter_custom_native_splash-varsity.yaml')
          .writeAsStringSync('background_color: "#222222"\n');
      File('${dir.path}/flutter_custom_native_splash.promo.yaml')
          .writeAsStringSync('title: Promo\n');
      final discovered = YamlSplashConfig.discoverFlavorFiles(
        dir.path,
        baseConfig: cfg,
      );
      expect(discovered['varsity']!.backgroundColorHex, '#222222');
      expect(discovered['varsity']!.maxTimeoutMs, 45000);
      expect(discovered['promo']!.title, 'Promo');
      expect(discovered['promo']!.flavor, 'promo');
      expect(
        YamlSplashConfig.discoverFlavorFiles('${dir.path}/missing'),
        isEmpty,
      );
    });

    test('parses dark mode auto, true, and false', () {
      expect(const YamlSplashConfig().darkMode, 'auto');
      expect(YamlSplashConfig.fromYamlString('dark: true\n').darkMode, 'true');
      expect(
          YamlSplashConfig.fromYamlString('dark: false\n').darkMode, 'false',);
      expect(YamlSplashConfig.fromYamlString('dark: auto\n').darkMode, 'auto');
    });
  });
}
