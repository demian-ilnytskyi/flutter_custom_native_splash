import 'dart:io';

import 'package:flutter_custom_native_splash/src/real_capture/corpus.dart';
import 'package:flutter_custom_native_splash/src/real_capture/host_app.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  test('loadCorpus parses ids, themes, and flavor', () {
    final tmp = Directory.systemTemp.createTempSync('corpus_test_');
    addTearDown(() => tmp.deleteSync(recursive: true));
    final file = File(p.join(tmp.path, 'corpus.yaml'))
      ..writeAsStringSync('''
entries:
  - id: app_one_home
    project_root: /tmp/app_one
    page_path: lib/home_page.dart
    flavor: tignes
    themes: [light, dark]
    yaml_overrides:
      native_progress_max: 50
''');
    final entries = loadCorpus(file.path);
    expect(entries, hasLength(1));
    final e = entries.first;
    expect(e.id, 'app_one_home');
    expect(e.projectRoot, '/tmp/app_one');
    expect(e.pagePath, 'lib/home_page.dart');
    expect(e.flavor, 'tignes');
    expect(e.themes, ['light', 'dark']);
    expect(e.yamlOverrides['native_progress_max'], 50);
  });

  test('loadCorpus throws FormatException on duplicate id', () {
    final tmp = Directory.systemTemp.createTempSync('corpus_dup_');
    addTearDown(() => tmp.deleteSync(recursive: true));
    final file = File(p.join(tmp.path, 'corpus.yaml'))
      ..writeAsStringSync('''
entries:
  - id: dup_id
    project_root: /tmp/a
    page_path: lib/a.dart
  - id: dup_id
    project_root: /tmp/b
    page_path: lib/b.dart
''');
    expect(() => loadCorpus(file.path), throwsFormatException);
  });

  test('private corpus meets >= 100 distinct pages with per-app minimums', () {
    final privateFile = File('tool/real_capture/private_corpus.yaml');
    if (!privateFile.existsSync()) return;
    final entries = loadCorpus(privateFile.path);
    assertCorpusMinimums(entries);
  });

  test('HostApp.prepare generates SplashActivity.kt and AppDelegate.swift',
      () async {
    final tmp = Directory.systemTemp.createTempSync('host_app_prep_');
    addTearDown(() => tmp.deleteSync(recursive: true));
    const entry = CorpusEntry(
      id: 'simple_splash',
      projectRoot: '.',
      pagePath: 'test/fixtures/simple_splash.dart',
    );
    final hostRoot = await HostApp.prepare(entry, workDir: tmp.path);
    expect(
      File(
        p.join(
          hostRoot,
          'android/app/src/main/kotlin/com/example/splashhost/splash_host/SplashActivity.kt',
        ),
      ).existsSync(),
      isTrue,
    );
    expect(
      File(p.join(hostRoot, 'ios/Runner/AppDelegate.swift')).existsSync(),
      isTrue,
    );
  });
}
