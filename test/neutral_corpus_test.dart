import 'dart:io';

import 'package:flutter_custom_native_splash/src/dart_splash_parser.dart';
import 'package:flutter_custom_native_splash/src/real_capture/corpus.dart';
import 'package:flutter_custom_native_splash/src/real_capture/neutralizer.dart';
import 'package:flutter_custom_native_splash/src/splash_ir.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;

const _forbiddenTokens = [
  'pistemapper',
  'piste',
  'keepr',
  'fwipp',
  'beneficial',
  'planner',
  'pixelfield',
  'varsity',
  'tignes',
  'codinghouse',
  'sentry',
  'firebase',
  'supabase',
  'http://',
  'https://',
];

void _collectStructure(
  SplashNode node,
  List<String> types,
  List<String> texts,
  List<String> assets,
) {
  types.add(node.runtimeType.toString());
  switch (node) {
    case TextNode(:final text):
      texts.add(text);
    case ImageAssetNode(:final assetPath):
      assets.add(assetPath);
    case SvgAssetNode(:final assetPath):
      assets.add(assetPath);
    case DecoratedBoxNode(:final child):
      if (child != null) _collectStructure(child, types, texts, assets);
    case ClipRRectNode(:final child):
      if (child != null) _collectStructure(child, types, texts, assets);
    case BlurNode(:final child):
      if (child != null) _collectStructure(child, types, texts, assets);
    case PaddingNode(:final child):
      if (child != null) _collectStructure(child, types, texts, assets);
    case CenterNode(:final child):
      if (child != null) _collectStructure(child, types, texts, assets);
    case AlignNode(:final child):
      if (child != null) _collectStructure(child, types, texts, assets);
    case PositionedNode(:final child):
      _collectStructure(child, types, texts, assets);
    case ExpandedNode(:final child):
      if (child != null) _collectStructure(child, types, texts, assets);
    case SafeAreaNode(:final child):
      if (child != null) _collectStructure(child, types, texts, assets);
    case ColumnNode(:final children):
      for (final c in children) {
        _collectStructure(c, types, texts, assets);
      }
    case RowNode(:final children):
      for (final c in children) {
        _collectStructure(c, types, texts, assets);
      }
    case StackNode(:final children):
      for (final c in children) {
        _collectStructure(c, types, texts, assets);
      }
    case SizedBoxNode(:final width, :final height, :final child):
      types.add('sized:${width ?? 'null'}x${height ?? 'null'}');
      if (child != null) _collectStructure(child, types, texts, assets);
    case ProgressBarNode():
    case PercentTextNode():
      break;
  }
}

void main() {
  test('neutral corpus has no forbidden tokens', () {
    final dirsToScan = ['test/corpus', 'test/goldens'];
    final filesToScan = <File>[
      if (File('tool/real_capture/corpus.yaml').existsSync())
        File('tool/real_capture/corpus.yaml'),
    ];
    for (final d in dirsToScan) {
      final dir = Directory(d);
      if (!dir.existsSync()) continue;
      filesToScan.addAll(dir.listSync(recursive: true).whereType<File>());
    }
    const textExts = {'.dart', '.yaml', '.yml', '.json', '.svg', '.md', '.txt'};
    for (final file in filesToScan) {
      if (!textExts.contains(p.extension(file.path).toLowerCase())) continue;
      final content = file.readAsStringSync().toLowerCase();
      for (final token in _forbiddenTokens) {
        expect(
          content,
          isNot(contains(token)),
          reason: 'Forbidden token "$token" found in ${file.path}',
        );
      }
    }
  });

  test('neutral corpus meets the 100 page minimum', () {
    final entries = loadCorpus('tool/real_capture/corpus.yaml');
    assertCorpusMinimums(entries);
  });

  test('neutral page keeps IR structure', () async {
    final tmp = Directory.systemTemp.createTempSync('neutralizer_test_');
    addTearDown(() => tmp.deleteSync(recursive: true));
    const priv = CorpusEntry(
      id: 'pistemapper_simple_splash',
      projectRoot: '.',
      pagePath: 'test/fixtures/simple_splash.dart',
    );
    final neutral = await Neutralizer.neutralize(priv, corpusRoot: tmp.path);
    expect(neutral.id, 'a1_simple_splash');
    expect(neutral.projectRoot, tmp.path);

    final origIr = DartSplashParser.parseFile(
      projectRoot: priv.projectRoot,
      filePath: priv.pagePath,
    );
    final neutIr = DartSplashParser.parseFile(
      projectRoot: neutral.projectRoot,
      filePath: neutral.pagePath,
    );

    final origTypes = <String>[];
    final origTexts = <String>[];
    final origAssets = <String>[];
    _collectStructure(origIr.root, origTypes, origTexts, origAssets);

    final neutTypes = <String>[];
    final neutTexts = <String>[];
    final neutAssets = <String>[];
    _collectStructure(neutIr.root, neutTypes, neutTexts, neutAssets);

    expect(neutTypes, origTypes);
    expect(neutTexts, isNotEmpty);
    expect(neutTexts.first, isNot(origTexts.first));
    expect(neutAssets.length, origAssets.length);

    final origImg = img.decodeImage(
      File(p.join(priv.projectRoot, origAssets.first)).readAsBytesSync(),
    )!;
    final neutImg = img.decodeImage(
      File(p.join(neutral.projectRoot, neutAssets.first)).readAsBytesSync(),
    )!;
    expect(neutImg.width, origImg.width);
    expect(neutImg.height, origImg.height);
  });
}
