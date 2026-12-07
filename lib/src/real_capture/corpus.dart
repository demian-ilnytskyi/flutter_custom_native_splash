import 'dart:io';

import 'package:yaml/yaml.dart';

/// A single page entry in a real-capture corpus manifest.
class CorpusEntry {
  const CorpusEntry({
    required this.id,
    required this.projectRoot,
    required this.pagePath,
    this.flavor,
    this.themes = const ['light'],
    this.yamlOverrides = const {},
  });

  final String id;
  final String projectRoot;
  final String pagePath;
  final String? flavor;
  final List<String> themes;
  final Map<String, Object?> yamlOverrides;
}

/// Loads corpus entries from a YAML manifest at [path].
///
/// Throws [FormatException] if the YAML structure is invalid or contains
/// duplicate entry IDs.
List<CorpusEntry> loadCorpus(String path) {
  final file = File(path);
  if (!file.existsSync()) {
    throw FileSystemException('Corpus manifest not found', path);
  }
  final parsed = loadYaml(file.readAsStringSync());
  if (parsed is! YamlMap || parsed['entries'] is! YamlList) {
    throw const FormatException('Expected top-level "entries" list in corpus');
  }
  final list = parsed['entries'] as YamlList;
  final seenIds = <String>{};
  final entries = <CorpusEntry>[];

  for (final item in list) {
    if (item is! YamlMap) {
      throw const FormatException('Each corpus entry must be a YAML map');
    }
    final id = item['id']?.toString();
    final projectRoot = item['project_root']?.toString();
    final pagePath = item['page_path']?.toString();
    if (id == null ||
        id.isEmpty ||
        projectRoot == null ||
        projectRoot.isEmpty ||
        pagePath == null ||
        pagePath.isEmpty) {
      throw const FormatException(
        'Corpus entry requires non-empty id, project_root, and page_path',
      );
    }
    if (!seenIds.add(id)) {
      throw FormatException('Duplicate corpus entry id: $id');
    }

    final themesRaw = item['themes'];
    final themes = themesRaw is YamlList
        ? themesRaw.map((e) => e.toString()).toList()
        : const <String>['light'];

    final overridesRaw = item['yaml_overrides'];
    final overrides = <String, Object?>{};
    if (overridesRaw is YamlMap) {
      for (final entry in overridesRaw.entries) {
        overrides[entry.key.toString()] = entry.value;
      }
    }

    entries.add(
      CorpusEntry(
        id: id,
        projectRoot: projectRoot,
        pagePath: pagePath,
        flavor: item['flavor']?.toString(),
        themes: themes,
        yamlOverrides: overrides,
      ),
    );
  }
  return entries;
}

/// Verifies that [entries] has at least 100 distinct `(projectRoot, pagePath)`
/// pairs and meets the per-app minimum counts.
void assertCorpusMinimums(List<CorpusEntry> entries) {
  final distinctPages = <String>{};
  final perApp = <String, Set<String>>{};

  for (final e in entries) {
    final pageKey = '${e.projectRoot}::${e.pagePath}';
    distinctPages.add(pageKey);
    final prefix = _appPrefixFor(e.id);
    if (prefix != null) {
      perApp.putIfAbsent(prefix, () => <String>{}).add(pageKey);
    }
  }

  if (distinctPages.length < 100) {
    throw StateError(
      'Corpus has ${distinctPages.length} distinct pages; expected >= 100',
    );
  }

  const mins = <String, int>{
    'app1': 30,
    'app2': 20,
    'app3': 20,
    'app4': 15,
    'app5': 15,
  };
  for (final req in mins.entries) {
    final count = perApp[req.key]?.length ?? 0;
    if (count < req.value) {
      throw StateError(
        'App ${req.key} has $count distinct pages; expected >= ${req.value}',
      );
    }
  }
}

String? _appPrefixFor(String id) {
  if (id.startsWith('pistemapper_') || id.startsWith('a1_')) return 'app1';
  if (id.startsWith('keepr_') || id.startsWith('a2_')) return 'app2';
  if (id.startsWith('fwipp_') || id.startsWith('a3_')) return 'app3';
  if (id.startsWith('beneficial_') || id.startsWith('a4_')) return 'app4';
  if (id.startsWith('planner_') || id.startsWith('a5_')) return 'app5';
  return null;
}
