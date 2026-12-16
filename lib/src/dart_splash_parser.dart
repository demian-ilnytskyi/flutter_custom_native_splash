import 'dart:convert';
import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:flutter_custom_native_splash/src/screen_util_scales.dart';
import 'package:flutter_custom_native_splash/src/splash_ir.dart';
import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

/// Parses a Flutter splash screen `.dart` file into a [SplashScreenIr].
abstract final class DartSplashParser {
  static SplashScreenIr parseFile({
    required String projectRoot,
    required String filePath,
    String? flavor,
    String percentParam = 'progress',
    Brightness brightness = Brightness.light,
    ({double width, double height})? deviceDp,
  }) {
    final spec = detectScreenUtil(projectRoot);
    if (spec == null) {
      return _parseOnce(
        projectRoot: projectRoot,
        filePath: filePath,
        flavor: flavor,
        percentParam: percentParam,
        brightness: brightness,
      );
    }
    SplashScreenIr at(double w, double h) => _parseOnce(
          projectRoot: projectRoot,
          filePath: filePath,
          flavor: flavor,
          percentParam: percentParam,
          brightness: brightness,
          spec: spec,
          deviceW: w,
          deviceH: h,
        );
    final dw = spec.designWidth;
    final dh = spec.designHeight;
    if (deviceDp != null) {
      final ir = at(deviceDp.width, deviceDp.height);
      return SplashScreenIr(
        root: ir.root,
        backgroundColor: ir.backgroundColor,
        screenUtil: spec,
      );
    }
    final base = at(dw, dh);
    final scales = ScreenUtilScales.infer(
      base.root,
      at(dw * 2, dh).root,
      at(dw, dh * 2).root,
      at(dw * 2, dh * 2).root,
    );
    return SplashScreenIr(
      root: base.root,
      backgroundColor: base.backgroundColor,
      screenUtil: spec,
      scales: scales,
    );
  }

  /// Reads `ScreenUtilInit(designSize: Size(w, h))` from the project's
  /// `lib/` sources, or `null` when the project does not use it.
  static ScreenUtilSpec? detectScreenUtil(String projectRoot) {
    final lib = Directory(p.join(projectRoot, 'lib'));
    if (!lib.existsSync()) return null;
    for (final f in lib.listSync(recursive: true).whereType<File>()) {
      if (!f.path.endsWith('.dart')) continue;
      final text = f.readAsStringSync();
      final at = text.indexOf('ScreenUtilInit(');
      if (at < 0) continue;
      final window = text.substring(at, (at + 600).clamp(0, text.length));
      final size = RegExp(
        r'designSize:\s*(?:const\s*)?Size\(\s*([\d.]+)\s*,\s*([\d.]+)\s*\)',
      ).firstMatch(window);
      if (size == null) continue;
      final minText =
          RegExp(r'minTextAdapt:\s*(true|false)').firstMatch(window);
      return ScreenUtilSpec(
        designWidth: double.parse(size.group(1)!),
        designHeight: double.parse(size.group(2)!),
        minTextAdapt: minText?.group(1) != 'false',
      );
    }
    return null;
  }

  static SplashScreenIr _parseOnce({
    required String projectRoot,
    required String filePath,
    String? flavor,
    String percentParam = 'progress',
    Brightness brightness = Brightness.light,
    ScreenUtilSpec? spec,
    double? deviceW,
    double? deviceH,
  }) {
    final split = splitEntry(filePath);
    final absEntry = p.isAbsolute(split.path)
        ? p.normalize(split.path)
        : p.normalize(p.join(projectRoot, split.path));
    if (!File(absEntry).existsSync()) {
      throw StateError('Flutter splash file not found at $absEntry');
    }

    final pkgName = _readPackageName(projectRoot);
    final translations = _loadTranslations(projectRoot);
    final ctx = _ParseContext(
      projectRoot: projectRoot,
      packageName: pkgName,
      translations: translations,
      flavor: flavor,
      percentParam: percentParam,
      brightness: brightness,
      scaleW: spec != null && deviceW != null ? deviceW / spec.designWidth : 1,
      scaleH: spec != null && deviceH != null ? deviceH / spec.designHeight : 1,
      minTextAdapt: spec?.minTextAdapt ?? true,
    )..loadFileRecursive(absEntry);

    final entryUnit = ctx.units[absEntry]!;
    final entryClass = _findEntryWidgetClass(entryUnit, split.widget);
    if (entryClass == null) {
      throw StateError(
        split.widget == null
            ? 'No StatelessWidget/StatefulWidget found in $absEntry'
            : 'Widget ${split.widget} not found in $absEntry',
      );
    }

    final rootNode = ctx.evalWidgetClass(entryClass, const {});
    final bgColor = _extractBackgroundColor(rootNode);
    return SplashScreenIr(root: rootNode, backgroundColor: bgColor);
  }

  static String? _readPackageName(String projectRoot) {
    final pubspec = File(p.join(projectRoot, 'pubspec.yaml'));
    if (!pubspec.existsSync()) return null;
    final parsed = loadYaml(pubspec.readAsStringSync());
    return parsed is YamlMap ? parsed['name']?.toString() : null;
  }

  static Map<String, dynamic> _loadTranslations(String projectRoot) {
    for (final rel in [
      'assets/i18n',
      'assets/translations',
      'assets/l10n',
      'lib/l10n',
    ]) {
      final dir = Directory(p.join(projectRoot, rel));
      if (!dir.existsSync()) continue;
      final enFile = File(p.join(dir.path, 'en.json'));
      final target = enFile.existsSync()
          ? enFile
          : dir
              .listSync()
              .whereType<File>()
              .where((f) => f.path.endsWith('.json'))
              .firstOrNull;
      if (target != null) {
        final decoded = jsonDecode(target.readAsStringSync());
        if (decoded is Map<String, dynamic>) return decoded;
      }
    }
    return const {};
  }

  static ({String path, String? widget}) splitEntry(String value) {
    final i = value.lastIndexOf(':');
    if (i <= 0 || i == value.length - 1) return (path: value, widget: null);
    final name = value.substring(i + 1);
    if (!RegExp(r'^[A-Za-z_]\w*$').hasMatch(name)) {
      return (path: value, widget: null);
    }
    return (path: value.substring(0, i), widget: name);
  }

  static ClassDeclaration? _findEntryWidgetClass(
    CompilationUnit unit, [
    String? name,
  ]) {
    if (name != null) {
      for (final decl in unit.declarations) {
        if (decl is ClassDeclaration && decl.namePart.typeName.lexeme == name) {
          return decl;
        }
      }
      return null;
    }
    ClassDeclaration? firstPrivate;
    for (final decl in unit.declarations) {
      if (decl is ClassDeclaration && _isWidgetClass(decl)) {
        if (!decl.namePart.typeName.lexeme.startsWith('_')) return decl;
        firstPrivate ??= decl;
      }
    }
    return firstPrivate;
  }

  static bool _isWidgetClass(ClassDeclaration decl) {
    final sup = decl.extendsClause?.superclass.name.lexeme;
    return sup == 'StatelessWidget' || sup == 'StatefulWidget';
  }

  static SplashColor _extractBackgroundColor(SplashNode node) {
    if (node is DecoratedBoxNode &&
        node.color != null &&
        node.color!.alpha > 0) {
      return node.color!;
    }
    return const SplashColor(0xFFFFFFFF);
  }
}

class _ParseContext {
  _ParseContext({
    required this.projectRoot,
    required this.packageName,
    required this.translations,
    this.flavor,
    this.percentParam = 'progress',
    this.brightness = Brightness.light,
    this.scaleW = 1,
    this.scaleH = 1,
    this.minTextAdapt = true,
  });

  final double scaleW;
  final double scaleH;
  final bool minTextAdapt;
  int _materialDepth = 0;
  bool _themeHeightResolved = false;
  double? _themeBodyMediumHeight;

  double? _inheritedTextHeight() {
    if (_materialDepth == 0) return null;
    if (!_themeHeightResolved) {
      _themeHeightResolved = true;
      _themeBodyMediumHeight = _resolveThemeBodyMediumHeight();
    }
    return _themeBodyMediumHeight;
  }

  bool _themeFontResolved = false;
  String? _themeFontFamily;

  String? _inheritedFontFamily() {
    if (_materialDepth == 0) return null;
    if (!_themeFontResolved) {
      _themeFontResolved = true;
      _themeFontFamily = _resolveThemeFontFamily();
    }
    return _themeFontFamily;
  }

  String? _resolveThemeFontFamily() {
    final libDir = Directory(p.join(projectRoot, 'lib'));
    if (!libDir.existsSync()) return null;
    final files = <File>[];
    final sources = <String, String>{};
    for (final e in libDir.listSync(recursive: true)) {
      if (e is! File || !e.path.endsWith('.dart')) continue;
      final src = e.readAsStringSync();
      sources[e.path] = src;
      if (src.contains('ThemeData(') && src.contains('fontFamily:')) {
        files.add(e);
      }
    }
    if (files.isEmpty) return null;
    files.sort((a, b) {
      final fa = flavor != null && p.basename(a.path).contains(flavor!) ? 0 : 1;
      final fb = flavor != null && p.basename(b.path).contains(flavor!) ? 0 : 1;
      return fa.compareTo(fb);
    });
    final m = RegExp(
      r'''fontFamily:\s*(?:'([^']*)'|"([^"]*)"|([A-Za-z_][\w.]*))''',
    ).firstMatch(sources[files.first.path]!);
    if (m == null) return null;
    final literal = m.group(1) ?? m.group(2);
    if (literal != null) return literal;
    final name = m.group(3)!.split('.').last;
    final decl = RegExp(
      "const\\s+(?:String\\s+)?$name\\s*=\\s*['\"]([^'\"]*)['\"]",
    );
    for (final src in sources.values) {
      final d = decl.firstMatch(src);
      if (d != null) return d.group(1);
    }
    return null;
  }

  double? _resolveThemeBodyMediumHeight() {
    final libDir = Directory(p.join(projectRoot, 'lib'));
    if (!libDir.existsSync()) return null;
    final candidates = <String>[];
    for (final e in libDir.listSync(recursive: true)) {
      if (e is! File || !e.path.endsWith('.dart')) continue;
      final src = e.readAsStringSync();
      if (src.contains('TextTheme(') && src.contains('bodyMedium:')) {
        candidates.add(e.path);
      }
    }
    if (candidates.isEmpty) return null;
    candidates.sort((a, b) {
      final fa = flavor != null && p.basename(a).contains(flavor!) ? 0 : 1;
      final fb = flavor != null && p.basename(b).contains(flavor!) ? 0 : 1;
      return fa != fb ? fa - fb : a.compareTo(b);
    });
    final file = candidates.first;
    loadFileRecursive(file);
    final unit = units[p.normalize(file)];
    if (unit == null) return null;
    final finder = _BodyMediumFinder();
    unit.accept(finder);
    final expr = finder.found;
    return expr == null ? null : _styleHeight(expr, null, 0);
  }

  double? _styleHeight(Expression expr, String? cls, int depth) {
    if (depth > 8) return null;
    if (expr is PrefixedIdentifier) {
      return _fieldStyleHeight(
        expr.prefix.name,
        expr.identifier.name,
        depth,
      );
    }
    if (expr is SimpleIdentifier && cls != null) {
      return _fieldStyleHeight(cls, expr.name, depth);
    }
    final args = expr is InstanceCreationExpression
        ? expr.argumentList.arguments
        : (expr is MethodInvocation ? expr.argumentList.arguments : null);
    if (args == null) return null;
    for (final arg in args) {
      if (arg is NamedArgument && arg.name.lexeme == 'height') {
        return _evalDouble(arg.argumentExpression, const {});
      }
    }
    if (expr is MethodInvocation &&
        expr.methodName.name == 'copyWith' &&
        expr.target != null) {
      return _styleHeight(expr.target!, cls, depth + 1);
    }
    return null;
  }

  double? _fieldStyleHeight(String cls, String field, int depth) {
    final decl = classes[cls];
    if (decl == null) return null;
    for (final member in decl.body.members) {
      if (member is! FieldDeclaration) continue;
      for (final v in member.fields.variables) {
        if (v.name.lexeme == field && v.initializer != null) {
          return _styleHeight(v.initializer!, cls, depth + 1);
        }
      }
    }
    return null;
  }

  final String projectRoot;
  final String? packageName;
  final Map<String, dynamic> translations;
  final String? flavor;
  final String percentParam;
  final Brightness brightness;

  final Map<String, CompilationUnit> units = {};
  final Map<String, ClassDeclaration> classes = {};
  final Map<String, Object?> topLevelVars = {};
  final Map<String, FunctionDeclaration> topLevelFunctions = {};
  final Map<String, Map<String, Object?>> classStatics = {};
  final Map<String, Map<String, MethodDeclaration>> classGetters = {};
  final Map<String, Map<String, MethodDeclaration>> classMethods = {};

  void loadFileRecursive(String absPath) {
    final normalized = p.normalize(absPath);
    if (units.containsKey(normalized)) return;
    final file = File(normalized);
    if (!file.existsSync()) return;

    final result = parseString(
      content: file.readAsStringSync(),
      path: normalized,
      throwIfDiagnostics: false,
    );
    final unit = result.unit;
    units[normalized] = unit;

    for (final directive in unit.directives) {
      if (directive is ImportDirective) {
        final uri = directive.uri.stringValue;
        if (uri == null) continue;
        final resolved = _resolveImport(normalized, uri);
        if (resolved != null) loadFileRecursive(resolved);
      }
    }

    for (final decl in unit.declarations) {
      if (decl is FunctionDeclaration) {
        topLevelFunctions[decl.name.lexeme] = decl;
      } else if (decl is TopLevelVariableDeclaration) {
        for (final v in decl.variables.variables) {
          if (v.initializer != null) {
            topLevelVars[v.name.lexeme] = _evalExpr(v.initializer!, const {});
          }
        }
      } else if (decl is ClassDeclaration) {
        final name = decl.namePart.typeName.lexeme;
        classes[name] = decl;
        final statics = <String, Object?>{};
        final getters = <String, MethodDeclaration>{};
        final methods = <String, MethodDeclaration>{};
        for (final member in decl.body.members) {
          if (member is FieldDeclaration && member.isStatic) {
            for (final v in member.fields.variables) {
              if (v.initializer != null) {
                statics[v.name.lexeme] = _evalExpr(v.initializer!, const {});
              }
            }
          } else if (member is MethodDeclaration && member.isStatic) {
            if (member.isGetter) {
              getters[member.name.lexeme] = member;
            } else {
              methods[member.name.lexeme] = member;
            }
          }
        }
        if (name == 'FlavorConfig' && flavor != null) {
          statics['currentFlavor'] = 'Flavor.$flavor';
          statics['isMultiResort'] = flavor == 'general' || flavor == 'lesarcs';
        }
        if (statics.isNotEmpty) classStatics[name] = statics;
        if (getters.isNotEmpty) classGetters[name] = getters;
        if (methods.isNotEmpty) classMethods[name] = methods;
      }
    }
  }

  String? _resolveImport(String fromFile, String uri) {
    if (uri.startsWith('dart:')) return null;
    if (uri.startsWith('package:')) {
      if (packageName == null || !uri.startsWith('package:$packageName/')) {
        return null;
      }
      final rel = uri.substring('package:$packageName/'.length);
      return p.normalize(p.join(projectRoot, 'lib', rel));
    }
    return p.normalize(p.join(p.dirname(fromFile), uri));
  }

  SplashNode evalWidgetClass(
    ClassDeclaration cls,
    Map<String, Object?> ctorArgs,
  ) {
    final scope = Map<String, Object?>.from(ctorArgs);
    final fieldTypes = <String, String>{};
    for (final member in cls.body.members) {
      if (member is FieldDeclaration && !member.isStatic) {
        final typeName = member.fields.type?.toSource() ?? '';
        for (final v in member.fields.variables) {
          fieldTypes[v.name.lexeme] = typeName;
        }
      }
    }
    // Apply field defaults from constructor parameters & track dynamic percent
    for (final member in cls.body.members) {
      if (member is ConstructorDeclaration) {
        for (final param in member.parameters.parameters) {
          final name = param.name?.lexeme;
          if (name == null || name == 'key' || scope.containsKey(name)) {
            continue;
          }
          final defExpr = param.defaultClause?.value;
          final defVal =
              defExpr != null ? _evalExpr(defExpr, scope) : null;
          final hasSplashAnnotation = param.metadata.any(
            (m) => const {'splash', 'splashPercent', 'SplashPercent'}
                .contains(m.name.name),
          );
          final fType = fieldTypes[name] ?? '';
          final isProgressParam = ctorArgs.isEmpty &&
              (hasSplashAnnotation ||
                  name == percentParam ||
                  ((fType == 'int' ||
                          fType == 'double' ||
                          fType == 'num' ||
                          fType.startsWith('ValueListenable')) &&
                      (defVal == null || defVal == 0 || defVal == 0.0)));
          if (isProgressParam) {
            scope[name] = _dynamicProgress;
          } else if (defVal != null) {
            scope[name] = defVal;
          }
        }
      }
    }

    var buildMethod = _findBuildMethod(cls);
    if (buildMethod == null &&
        cls.extendsClause?.superclass.name.lexeme == 'StatefulWidget') {
      final stateClass = _findStateClass(cls.namePart.typeName.lexeme);
      if (stateClass != null) {
        for (final member in stateClass.body.members) {
          if (member is FieldDeclaration && !member.isStatic) {
            for (final v in member.fields.variables) {
              if (v.initializer != null && !scope.containsKey(v.name.lexeme)) {
                scope[v.name.lexeme] = _evalExpr(v.initializer!, scope);
              }
            }
          }
        }
        buildMethod = _findBuildMethod(stateClass);
      }
    }
    if (buildMethod == null) {
      return const SizedBoxNode();
    }

    final body = buildMethod.body;
    if (body is ExpressionFunctionBody) {
      return _evalWidget(body.expression, scope);
    }
    if (body is BlockFunctionBody) {
      final localScope = Map<String, Object?>.from(scope);
      for (final stmt in body.block.statements) {
        if (stmt is VariableDeclarationStatement) {
          for (final v in stmt.variables.variables) {
            if (v.initializer != null) {
              localScope[v.name.lexeme] =
                  _exprUsesDynamicProgress(v.initializer!, localScope)
                      ? _dynamicProgress
                      : _evalExpr(v.initializer!, localScope);
            }
          }
        } else if (stmt is ReturnStatement && stmt.expression != null) {
          return _evalWidget(stmt.expression!, localScope);
        }
      }
    }
    return const SizedBoxNode();
  }

  MethodDeclaration? _findBuildMethod(ClassDeclaration cls) {
    for (final m in cls.body.members) {
      if (m is MethodDeclaration && m.name.lexeme == 'build') return m;
    }
    return null;
  }

  ClassDeclaration? _findStateClass(String widgetName) {
    for (final cls in classes.values) {
      final sup = cls.extendsClause?.superclass;
      if (sup?.name.lexeme == 'State') {
        final args = sup?.typeArguments?.arguments;
        if (args != null &&
            args.isNotEmpty &&
            args.first.toSource() == widgetName) {
          return cls;
        }
      }
    }
    return null;
  }

  SplashNode _evalWidget(Expression expr, Map<String, Object?> scope) {
    if (expr is SimpleIdentifier && scope[expr.name] is SplashNode) {
      return scope[expr.name]! as SplashNode;
    }
    if (expr is InstanceCreationExpression) {
      final (typeName, namedCtor) = _splitConstructorName(expr.constructorName);
      return _evalInvocation(
        typeName,
        namedCtor,
        expr.argumentList,
        scope,
      );
    }
    if (expr is MethodInvocation) {
      final target = expr.target;
      if (target is SimpleIdentifier) {
        return _evalInvocation(
          target.name,
          expr.methodName.name,
          expr.argumentList,
          scope,
        );
      }
      return _evalInvocation(
        expr.methodName.name,
        null,
        expr.argumentList,
        scope,
      );
    }
    if (expr is ConditionalExpression) {
      final cond = _evalExpr(expr.condition, scope);
      final branch = cond == true ? expr.thenExpression : expr.elseExpression;
      return _evalWidget(branch, scope);
    }
    return const SizedBoxNode();
  }

  SplashNode _evalInvocation(
    String typeName,
    String? namedCtor,
    ArgumentList args,
    Map<String, Object?> scope,
  ) {
    final named = <String, Expression>{};
    final positional = <Expression>[];
    for (final arg in args.arguments) {
      if (arg is NamedArgument) {
        named[arg.name.lexeme] = arg.argumentExpression;
      } else {
        positional.add(arg.argumentExpression);
      }
    }

    SplashNode? evalChild([String key = 'child']) =>
        named[key] != null ? _evalWidget(named[key]!, scope) : null;

    if (typeName == 'SplashIgnore') return const SizedBoxNode();

    // Non-visual wrapper widgets -> unwrap child/body
    if (const {'BlocListener', 'Theme', 'Material', 'Builder'}
        .contains(typeName)) {
      if (typeName != 'Material') return evalChild() ?? const SizedBoxNode();
      _materialDepth++;
      try {
        return evalChild() ?? const SizedBoxNode();
      } finally {
        _materialDepth--;
      }
    }
    if (typeName == 'Scaffold') {
      _materialDepth++;
      final SplashNode body;
      SplashNode? appBarNode;
      try {
        body = evalChild('body') ?? const SizedBoxNode();
        if (named['appBar'] != null) {
          appBarNode = _evalAppBar(named['appBar']!, scope);
        }
      } finally {
        _materialDepth--;
      }
      final content = appBarNode != null
          ? ColumnNode(
              crossAxisAlignment: 'stretch',
              children: [appBarNode, ExpandedNode(child: body)],
            )
          : body;
      final bg = named['backgroundColor'] != null
          ? _evalColor(named['backgroundColor']!, scope)
          : (brightness == Brightness.dark
              ? const SplashColor(0xFF121318)
              : const SplashColor(0xFFFAF8FF));
      if (bg.alpha > 0) {
        return DecoratedBoxNode(color: bg, child: content);
      }
      return content;
    }
    if (typeName == 'SafeArea') {
      return SafeAreaNode(child: evalChild());
    }
    if (typeName == 'Center') {
      return CenterNode(child: evalChild());
    }
    if (typeName == 'Align') {
      return AlignNode(
        alignment: named['alignment']?.toSource() ?? 'center',
        child: evalChild(),
      );
    }
    if (typeName == 'Expanded') {
      final flex = named['flex'] != null
          ? (_evalDouble(named['flex']!, scope)?.round() ?? 1)
          : 1;
      return ExpandedNode(flex: flex, child: evalChild());
    }
    if (typeName == 'Spacer') {
      final flex = named['flex'] != null
          ? (_evalDouble(named['flex']!, scope)?.round() ?? 1)
          : 1;
      return ExpandedNode(flex: flex);
    }
    if (typeName == 'Padding') {
      return PaddingNode(
        padding: named['padding'] != null
            ? _evalEdgeInsets(named['padding']!, scope)
            : const SplashEdgeInsets(),
        child: evalChild(),
      );
    }
    if (typeName == 'SizedBox') {
      final wExpr = named['width'];
      if (wExpr != null && _exprUsesDynamicProgress(wExpr, scope)) {
        return ProgressBarNode(
          fillColor: _findFillColorInTween(named['child'], scope) ??
              const SplashColor(0xFF111827),
          height: named['height'] != null
              ? (_evalDouble(named['height']!, scope) ?? 6)
              : 6,
        );
      }
      final isInf = wExpr != null && wExpr.toSource() == 'double.infinity';
      return SizedBoxNode(
        width:
            isInf ? null : (wExpr != null ? _evalDouble(wExpr, scope) : null),
        widthInfinity: isInf,
        height: named['height'] != null
            ? _evalDouble(named['height']!, scope)
            : null,
        child: evalChild(),
      );
    }
    if (typeName == 'ClipRRect') {
      return ClipRRectNode(
        borderRadius: named['borderRadius'] != null
            ? _evalBorderRadius(named['borderRadius']!, scope)
            : 0,
        child: evalChild(),
      );
    }
    if (typeName == 'BackdropFilter') {
      final sigma = _evalBlurSigma(named['filter'], scope);
      return BlurNode(sigmaX: sigma.x, sigmaY: sigma.y, child: evalChild());
    }
    if (typeName == 'DecoratedBox' || typeName == 'Container') {
      return _evalDecoratedOrContainer(typeName, named, scope);
    }
    if (typeName == 'Stack') {
      final fit = named['fit']?.toSource() ?? '';
      return StackNode(
        expand: fit.contains('expand'),
        children: _evalChildrenList(named['children'], scope),
      );
    }
    if (typeName == 'Positioned') {
      return _evalPositioned(named, scope);
    }
    if (typeName == 'Column') {
      return ColumnNode(
        mainAxisAlignment: named['mainAxisAlignment']?.toSource() ?? 'start',
        crossAxisAlignment: named['crossAxisAlignment']?.toSource() ?? 'center',
        mainAxisSizeMin:
            (named['mainAxisSize']?.toSource() ?? '').contains('min'),
        children: _evalChildrenList(named['children'], scope),
      );
    }
    if (typeName == 'Row') {
      return RowNode(
        mainAxisAlignment: named['mainAxisAlignment']?.toSource() ?? 'start',
        crossAxisAlignment: named['crossAxisAlignment']?.toSource() ?? 'center',
        children: _evalChildrenList(named['children'], scope),
      );
    }
    if (typeName == 'Text') {
      final style = named['style'] != null
          ? _evalTextStyle(named['style']!, scope)
          : const SplashTextStyle();
      if (positional.isNotEmpty &&
          (_exprUsesDynamicProgress(positional.first, scope) ||
              _isPercentTextExpr(positional.first) ||
              (positional.first is StringInterpolation &&
                  positional.first.toSource().contains('%') &&
                  positional.first
                      .toSource()
                      .toLowerCase()
                      .contains('progress')))) {
        return PercentTextNode(color: style.color, fontSize: style.fontSize);
      }
      final text = positional.isNotEmpty
          ? (_evalExpr(positional.first, scope)?.toString() ?? '')
          : '';
      return TextNode(
        text: text,
        textAlign: named['textAlign']?.toSource() ?? 'start',
        style: style,
      );
    }
    if (typeName == 'Image' && namedCtor == 'asset') {
      final asset = positional.isNotEmpty
          ? (_evalExpr(positional.first, scope)?.toString() ?? '')
          : '';
      return ImageAssetNode(
        assetPath: asset,
        width:
            named['width'] != null ? _evalDouble(named['width']!, scope) : null,
        height: named['height'] != null
            ? _evalDouble(named['height']!, scope)
            : null,
        fit: (named['fit']?.toSource() ?? '').contains('cover')
            ? 'cover'
            : 'contain',
      );
    }
    if (typeName == 'SvgPicture' && namedCtor == 'asset') {
      final asset = positional.isNotEmpty
          ? (_evalExpr(positional.first, scope)?.toString() ?? '')
          : '';
      return SvgAssetNode(
        assetPath: asset,
        width:
            named['width'] != null ? _evalDouble(named['width']!, scope) : null,
        height: named['height'] != null
            ? _evalDouble(named['height']!, scope)
            : null,
      );
    }
    if (typeName == 'LinearProgressIndicator' ||
        typeName == 'CircularProgressIndicator') {
      return ProgressBarNode(
        trackColor: named['backgroundColor'] != null
            ? _evalColor(named['backgroundColor']!, scope)
            : const SplashColor(0xFFE5E7EB),
        fillColor: named['color'] != null
            ? _evalColor(named['color']!, scope)
            : const SplashColor(0xFF111827),
        height: named['minHeight'] != null
            ? (_evalDouble(named['minHeight']!, scope) ?? 6)
            : 6,
        borderRadius: named['borderRadius'] != null
            ? _evalBorderRadius(named['borderRadius']!, scope)
            : 100,
      );
    }
    if (typeName == 'FractionallySizedBox' ||
        typeName == 'AnimatedFractionallySizedBox') {
      if (named['widthFactor'] != null) {
        return ProgressBarNode(
          fillColor: _findFillColorInTween(named['child'], scope) ??
              const SplashColor(0xFF111827),
        );
      }
    }
    if (typeName == 'FilledButton' ||
        typeName == 'ElevatedButton' ||
        typeName == 'OutlinedButton') {
      final isOutlined = typeName == 'OutlinedButton';
      final rawChild = evalChild();
      final labelColor = isOutlined
          ? const SplashColor(0xFF425E91)
          : const SplashColor(0xFFFFFFFF);
      final styledChild = rawChild is TextNode
          ? TextNode(
              text: rawChild.text,
              textAlign: 'center',
              style: SplashTextStyle(
                fontSize: rawChild.style.fontSize,
                fontWeight: 500,
                color: labelColor,
                height: rawChild.style.height ?? (20 / 14),
                fontFamily: rawChild.style.fontFamily,
              ),
            )
          : (rawChild ?? const SizedBoxNode());
      return PaddingNode(
        padding: const SplashEdgeInsets.symmetric(vertical: 4),
        child: DecoratedBoxNode(
          color: isOutlined ? null : const SplashColor(0xFF425E91),
          borderColor: isOutlined ? const SplashColor(0xFF74777F) : null,
          borderWidth: isOutlined ? 1 : 0,
          borderRadius: 20,
          child: PaddingNode(
            padding: const SplashEdgeInsets.symmetric(vertical: 10),
            child: CenterNode(child: styledChild),
          ),
        ),
      );
    }
    if (typeName == 'Slider') {
      return const PaddingNode(
        padding: SplashEdgeInsets.symmetric(horizontal: 24, vertical: 22),
        child: ProgressBarNode(
          trackColor: SplashColor(0xFFDDE2EC),
          fillColor: SplashColor(0xFF425E91),
          isSlider: true,
        ),
      );
    }
    if (typeName == 'ValueListenableBuilder' ||
        typeName == 'AnimatedBuilder' ||
        typeName == 'StreamBuilder' ||
        typeName == 'BlocBuilder') {
      final builderScope = Map<String, Object?>.from(scope);
      final builderExpr = _extractBuilderBody(named['builder'], builderScope);
      if (builderExpr != null) {
        return _evalWidget(builderExpr, builderScope);
      }
    }
    if (typeName == 'TweenAnimationBuilder') {
      return const ProgressBarNode();
    }

    // Custom widget class defined in parsed project files
    final customClass = classes[typeName];
    if (customClass != null) {
      final childArgs = <String, Object?>{};
      for (final entry in named.entries) {
        if (entry.key == 'key') continue;
        if (entry.key == 'child') {
          childArgs['child'] = _evalWidget(entry.value, scope);
        } else {
          childArgs[entry.key] = _evalExpr(entry.value, scope);
        }
      }
      return evalWidgetClass(customClass, childArgs);
    }

    return evalChild() ?? const SizedBoxNode();
  }

  SplashNode _evalDecoratedOrContainer(
    String typeName,
    Map<String, Expression> named,
    Map<String, Object?> scope,
  ) {
    var color =
        named['color'] != null ? _evalColor(named['color']!, scope) : null;
    var radius = 0.0;
    ImageAssetNode? bgImage;
    final dec = named['decoration'];
    final decArgs = dec is InstanceCreationExpression
        ? dec.argumentList.arguments
        : (dec is MethodInvocation ? dec.argumentList.arguments : null);
    if (decArgs != null) {
      for (final arg in decArgs) {
        if (arg is NamedArgument) {
          if (arg.name.lexeme == 'color') {
            color = _evalColor(arg.argumentExpression, scope);
          } else if (arg.name.lexeme == 'borderRadius') {
            radius = _evalBorderRadius(arg.argumentExpression, scope);
          } else if (arg.name.lexeme == 'image') {
            bgImage = _evalDecorationImage(arg.argumentExpression, scope);
          }
        }
      }
    }

    var child =
        named['child'] != null ? _evalWidget(named['child']!, scope) : null;
    if (named['width'] != null &&
        _exprUsesDynamicProgress(named['width']!, scope)) {
      return ProgressBarNode(
        fillColor: color ?? const SplashColor(0xFF111827),
        height: named['height'] != null
            ? (_evalDouble(named['height']!, scope) ?? 6)
            : 6,
        borderRadius: radius > 0 ? radius : 100,
      );
    }
    // Detect progress bar: DecoratedBox -> [SizedBox ->] ProgressBarNode
    final innerBar = child is ProgressBarNode
        ? child
        : (child is SizedBoxNode && child.child is ProgressBarNode
            ? child.child! as ProgressBarNode
            : null);
    if (innerBar != null) {
      final fillColor = _findFillColorInTween(named['child'], scope);
      final height = child is SizedBoxNode ? child.height : null;
      return ProgressBarNode(
        trackColor: color ?? innerBar.trackColor,
        fillColor: fillColor ?? innerBar.fillColor,
        height: height ?? innerBar.height,
        borderRadius: radius > 0 ? radius : innerBar.borderRadius,
      );
    }

    if (named['padding'] != null) {
      child = PaddingNode(
        padding: _evalEdgeInsets(named['padding']!, scope),
        child: child,
      );
    }
    if (bgImage != null) {
      return StackNode(
        expand: true,
        children: [bgImage, if (child != null) child],
      );
    }
    return DecoratedBoxNode(color: color, borderRadius: radius, child: child);
  }

  NodeList<Argument>? _invocationArgs(Expression? expr) {
    if (expr is InstanceCreationExpression) return expr.argumentList.arguments;
    if (expr is MethodInvocation) return expr.argumentList.arguments;
    return null;
  }

  ImageAssetNode? _evalDecorationImage(
    Expression expr,
    Map<String, Object?> scope,
  ) {
    final args = _invocationArgs(expr);
    if (args == null) return null;
    String? assetPath;
    var fit = 'contain';
    for (final arg in args) {
      if (arg is! NamedArgument) continue;
      if (arg.name.lexeme == 'image') {
        final imgArgs = _invocationArgs(arg.argumentExpression);
        if (imgArgs != null && imgArgs.isNotEmpty) {
          assetPath =
              _evalExpr(imgArgs.first.argumentExpression, scope)?.toString();
        }
      } else if (arg.name.lexeme == 'fit' &&
          arg.argumentExpression.toSource().contains('cover')) {
        fit = 'cover';
      }
    }
    if (assetPath == null || assetPath.isEmpty) return null;
    return ImageAssetNode(assetPath: assetPath, fit: fit);
  }

  SplashColor? _findFillColorInTween(
    Expression? expr,
    Map<String, Object?> scope,
  ) {
    if (expr == null) return null;
    final src = expr.toSource();
    final match = RegExp(r'Color\(\s*(0x[0-9a-fA-F]+)\s*\)').allMatches(src);
    if (match.isNotEmpty) {
      return SplashColor(int.parse(match.last.group(1)!));
    }
    return null;
  }

  PositionedNode _evalPositioned(
    Map<String, Expression> named,
    Map<String, Object?> scope,
  ) {
    final child = named['child'] != null
        ? _evalWidget(named['child']!, scope)
        : const SizedBoxNode();

    var usesSafeTop = false;
    var usesSafeBottom = false;
    double? top;
    double? topRel;
    var topOffset = 0.0;

    final topExpr = named['top'];
    if (topExpr != null) {
      final src = topExpr.toSource();
      if (src.contains('padding.top')) {
        usesSafeTop = true;
        top = _evalDoubleWithZeroedVars(topExpr, scope, {'padding.top'});
      } else if (src.contains('size.height')) {
        final match = RegExp(
          r'size\.height\s*\*\s*([0-9.]+)\s*([+-]\s*[0-9.]+)?',
        ).firstMatch(src);
        if (match != null) {
          topRel = double.tryParse(match.group(1)!);
          if (match.group(2) != null) {
            topOffset =
                double.tryParse(match.group(2)!.replaceAll(' ', '')) ?? 0.0;
          }
        }
      } else {
        top = _evalDouble(topExpr, scope);
      }
    }

    double? bottom;
    final bottomExpr = named['bottom'];
    if (bottomExpr != null) {
      if (bottomExpr.toSource().contains('padding.bottom')) {
        usesSafeBottom = true;
        bottom = _evalDoubleWithZeroedVars(
          bottomExpr,
          scope,
          {'padding.bottom'},
        );
      } else {
        bottom = _evalDouble(bottomExpr, scope);
      }
    }

    return PositionedNode(
      child: child,
      top: top,
      bottom: bottom,
      left: named['left'] != null ? _evalDouble(named['left']!, scope) : null,
      right:
          named['right'] != null ? _evalDouble(named['right']!, scope) : null,
      topRelativeToHeight: topRel,
      topOffset: topOffset,
      usesSafeTop: usesSafeTop,
      usesSafeBottom: usesSafeBottom,
    );
  }

  List<SplashNode> _evalChildrenList(
    Expression? expr,
    Map<String, Object?> scope,
  ) {
    if (expr is! ListLiteral) return const [];
    final out = <SplashNode>[];
    for (final elem in expr.elements) {
      _collectListElement(elem, scope, out);
    }
    return out;
  }

  bool _isSplashIgnore(Expression expr) =>
      (expr is InstanceCreationExpression &&
          _splitConstructorName(expr.constructorName).$1 == 'SplashIgnore') ||
      (expr is MethodInvocation &&
          expr.target == null &&
          expr.methodName.name == 'SplashIgnore');

  void _collectListElement(
    CollectionElement elem,
    Map<String, Object?> scope,
    List<SplashNode> out,
  ) {
    if (elem is Expression) {
      if (_isSplashIgnore(elem)) return;
      out.add(_evalWidget(elem, scope));
    } else if (elem is IfElement) {
      final cond = _evalExpr(elem.expression, scope);
      if (cond == true) {
        _collectListElement(elem.thenElement, scope, out);
      } else if (elem.elseElement != null) {
        _collectListElement(elem.elseElement!, scope, out);
      }
    } else if (elem is SpreadElement && elem.expression is ListLiteral) {
      for (final nested in (elem.expression as ListLiteral).elements) {
        _collectListElement(nested, scope, out);
      }
    }
  }

  Object? _evalExpr(Expression expr, Map<String, Object?> scope) {
    if (expr is SimpleStringLiteral) return expr.value;
    if (expr is StringInterpolation) {
      final buf = StringBuffer();
      for (final elem in expr.elements) {
        if (elem is InterpolationString) {
          buf.write(elem.value);
        } else if (elem is InterpolationExpression) {
          buf.write(_evalExpr(elem.expression, scope) ?? '');
        }
      }
      return buf.toString();
    }
    if (expr is IntegerLiteral) return expr.value;
    if (expr is DoubleLiteral) return expr.value;
    if (expr is BooleanLiteral) return expr.value;
    if (expr is ConditionalExpression) {
      final cond = _evalExpr(expr.condition, scope);
      return _evalExpr(
        cond == true ? expr.thenExpression : expr.elseExpression,
        scope,
      );
    }
    if (expr is SwitchExpression) {
      final target = _evalExpr(expr.expression, scope);
      for (final c in expr.cases) {
        final pat = c.guardedPattern.pattern.toSource();
        if (pat == '_' || pat == target?.toString()) {
          return _evalExpr(c.expression, scope);
        }
      }
    }
    if (expr is PrefixExpression && expr.operator.lexeme == '-') {
      final inner = _evalExpr(expr.operand, scope);
      if (inner is num) return -inner;
    }
    if (expr is PostfixExpression && expr.operator.lexeme == '!') {
      return _evalExpr(expr.operand, scope);
    }
    if (expr is InstanceCreationExpression) {
      final typeName = expr.constructorName.type.name.lexeme;
      return _evalCtorOrCall(typeName, expr.argumentList.arguments, scope);
    }
    if (expr is MethodInvocation &&
        expr.target == null &&
        expr.methodName.name.isNotEmpty &&
        expr.methodName.name[0] == expr.methodName.name[0].toUpperCase()) {
      return _evalCtorOrCall(
        expr.methodName.name,
        expr.argumentList.arguments,
        scope,
      );
    }
    if (expr is SimpleIdentifier) {
      if (scope.containsKey(expr.name)) return scope[expr.name];
      if (topLevelVars.containsKey(expr.name)) return topLevelVars[expr.name];
      if (expr.name == 'currentFlavor' && flavor != null) {
        return 'Flavor.$flavor';
      }
    }
    if (expr is PrefixedIdentifier) {
      final clsName = expr.prefix.name;
      final prop = expr.identifier.name;
      if (scope.containsKey(clsName)) {
        final target = scope[clsName];
        if (target is Map<String, Object?> && target.containsKey(prop)) {
          return target[prop];
        }
        final targetVal = target?.toString() ?? '';
        if (prop == 'name' && targetVal.contains('.')) {
          return targetVal.split('.').last;
        }
      }
      final cls = classStatics[clsName];
      if (cls != null && cls.containsKey(prop)) {
        return cls[prop];
      }
      final getter = classGetters[clsName]?[prop];
      if (getter != null && getter.body is ExpressionFunctionBody) {
        final getterScope = <String, Object?>{
          ...?cls,
          for (final e in (classGetters[clsName] ?? const {}).entries)
            if (e.key != prop &&
                !(cls?.containsKey(e.key) ?? false) &&
                e.value.body is ExpressionFunctionBody)
              e.key: _evalExpr(
                (e.value.body as ExpressionFunctionBody).expression,
                cls ?? const {},
              ),
        };
        return _evalExpr(
          (getter.body as ExpressionFunctionBody).expression,
          getterScope,
        );
      }
      if (clsName == 'FlutterCustomNativeSplash' && prop == 'channelName') {
        return _readChannelNameFromYaml() ??
            'com.example.flutter_custom_native_splash/splash';
      }
      return expr.toSource();
    }
    if (expr is PropertyAccess) {
      final name = expr.propertyName.name;
      final src = expr.toSource();
      if (src == 'Theme.of(context).brightness' ||
          src == 'MediaQuery.of(context).platformBrightness') {
        return brightness == Brightness.dark
            ? 'Brightness.dark'
            : 'Brightness.light';
      }
      if (const {'w', 'h', 'r', 'sp'}.contains(name) && expr.target != null) {
        final raw = _evalExpr(expr.target!, scope);
        if (raw is! num) return raw;
        final minScale = scaleW < scaleH ? scaleW : scaleH;
        final factor = switch (name) {
          'w' => scaleW,
          'h' => scaleH,
          'r' => minScale,
          _ => minTextAdapt ? minScale : scaleW,
        };
        return raw * factor;
      }
      if (expr.target != null) {
        final target = _evalExpr(expr.target!, scope);
        if (target is Map<String, Object?> && target.containsKey(name)) {
          return target[name];
        }
        if (name == 'name') {
          final targetVal = target?.toString() ?? '';
          if (targetVal.contains('.')) return targetVal.split('.').last;
        }
      }
    }
    if (expr is MethodInvocation &&
        expr.methodName.name == 'platformBrightnessOf' &&
        expr.target?.toSource() == 'MediaQuery') {
      return brightness == Brightness.dark
          ? 'Brightness.dark'
          : 'Brightness.light';
    }
    if (expr is MethodInvocation &&
        expr.methodName.name == 'extension' &&
        expr.target?.toSource() == 'Theme.of(context)') {
      final extType = expr.typeArguments?.arguments.firstOrNull?.toSource();
      return _resolveThemeExtension(extType);
    }
    if (expr is MethodInvocation && expr.methodName.name == 'tr') {
      final key = expr.target != null
          ? _evalExpr(expr.target!, scope)?.toString()
          : null;
      if (key != null) return _lookupTranslation(key);
    }
    if (expr is MethodInvocation && expr.target is SimpleIdentifier) {
      final clsName = (expr.target! as SimpleIdentifier).name;
      final fn = classMethods[clsName]?[expr.methodName.name];
      if (fn != null && fn.body is ExpressionFunctionBody) {
        final fnScope = <String, Object?>{...?classStatics[clsName]};
        final params = fn.parameters?.parameters ?? const <FormalParameter>[];
        final args = expr.argumentList.arguments;
        for (var i = 0; i < params.length && i < args.length; i++) {
          final pName = params[i].name?.lexeme;
          if (pName != null) {
            fnScope[pName] = _evalExpr(args[i].argumentExpression, scope);
          }
        }
        return _evalExpr(
          (fn.body as ExpressionFunctionBody).expression,
          fnScope,
        );
      }
    }
    if (expr is BinaryExpression) {
      final left = _evalExpr(expr.leftOperand, scope);
      final right = _evalExpr(expr.rightOperand, scope);
      if (left is num && right is num) {
        switch (expr.operator.lexeme) {
          case '+':
            return left + right;
          case '-':
            return left - right;
          case '*':
            return left * right;
          case '/':
            return right != 0 ? left / right : 0;
        }
      }
      if (expr.operator.lexeme == '==') return left == right;
      if (expr.operator.lexeme == '??') return left ?? right;
    }
    return null;
  }

  String _lookupTranslation(String key) {
    Object? current = translations;
    for (final part in key.split('.')) {
      if (current is Map && current.containsKey(part)) {
        current = current[part];
      } else {
        return key;
      }
    }
    return current?.toString() ?? key;
  }

  double? _evalDouble(Expression expr, Map<String, Object?> scope) {
    final val = _evalExpr(expr, scope);
    return val is num ? val.toDouble() : null;
  }

  double _evalDoubleWithZeroedVars(
    Expression expr,
    Map<String, Object?> scope,
    Set<String> zeroedSources,
  ) {
    if (zeroedSources.contains(expr.toSource())) return 0;
    if (expr is BinaryExpression) {
      final l =
          _evalDoubleWithZeroedVars(expr.leftOperand, scope, zeroedSources);
      final r =
          _evalDoubleWithZeroedVars(expr.rightOperand, scope, zeroedSources);
      if (expr.operator.lexeme == '+') return l + r;
      if (expr.operator.lexeme == '-') return l - r;
    }
    return _evalDouble(expr, scope) ?? 0;
  }

  Object? _evalCtorOrCall(
    String typeName,
    NodeList<Argument> args,
    Map<String, Object?> scope,
  ) {
    if (typeName == 'Color' && args.isNotEmpty) {
      final first = args.first;
      if (first is IntegerLiteral && first.value != null) {
        return SplashColor(first.value!);
      }
    }
    final fields = <String, Object?>{};
    for (final arg in args) {
      if (arg is NamedArgument) {
        fields[arg.name.lexeme] = _evalExpr(arg.argumentExpression, scope);
      }
    }
    return fields.isNotEmpty ? fields : null;
  }

  Map<String, Object?>? _resolveThemeExtension(String? extType) {
    final fn = (brightness == Brightness.dark
            ? topLevelFunctions['darkTheme']
            : null) ??
        topLevelFunctions['lightTheme'];
    if (fn == null) return null;
    final body = fn.functionExpression.body;
    Expression? retExpr;
    if (body is ExpressionFunctionBody) {
      retExpr = body.expression;
    } else if (body is BlockFunctionBody) {
      for (final stmt in body.block.statements) {
        if (stmt is ReturnStatement && stmt.expression != null) {
          retExpr = stmt.expression;
          break;
        }
      }
    }
    final themeArgs = retExpr is InstanceCreationExpression
        ? retExpr.argumentList.arguments
        : (retExpr is MethodInvocation ? retExpr.argumentList.arguments : null);
    if (themeArgs == null) return null;
    for (final arg in themeArgs) {
      if (arg is NamedArgument && arg.name.lexeme == 'extensions') {
        final exts = arg.argumentExpression;
        if (exts is ListLiteral) {
          for (final elem in exts.elements) {
            if (elem is Expression) {
              final typeName = elem is InstanceCreationExpression
                  ? elem.constructorName.type.name.lexeme
                  : (elem is MethodInvocation ? elem.methodName.name : null);
              if (extType == null || typeName == extType) {
                final val = _evalExpr(elem, const {});
                if (val is Map<String, Object?>) return val;
              }
            }
          }
        }
      }
    }
    return null;
  }

  SplashColor _evalColor(Expression expr, Map<String, Object?> scope) {
    if (expr is ConditionalExpression) {
      final cond = _evalExpr(expr.condition, scope);
      return _evalColor(
        cond == true ? expr.thenExpression : expr.elseExpression,
        scope,
      );
    }
    final src = expr.toSource();
    if (src == 'Colors.white') return const SplashColor(0xFFFFFFFF);
    if (src == 'Colors.black') return const SplashColor(0xFF000000);
    if (src == 'Colors.transparent') return const SplashColor(0x00000000);
    final evaluated = _evalExpr(expr, scope);
    if (evaluated is SplashColor) return evaluated;
    final args = expr is InstanceCreationExpression &&
            expr.constructorName.type.name.lexeme == 'Color'
        ? expr.argumentList.arguments
        : (expr is MethodInvocation && expr.methodName.name == 'Color'
            ? expr.argumentList.arguments
            : null);
    if (args != null && args.isNotEmpty) {
      final arg = args.first;
      if (arg is IntegerLiteral && arg.value != null) {
        return SplashColor(arg.value!);
      }
    }
    return const SplashColor(0xFF111827);
  }

  SplashEdgeInsets _evalEdgeInsets(
    Expression expr,
    Map<String, Object?> scope,
  ) {
    String? ctor;
    NodeList<Argument>? args;
    if (expr is InstanceCreationExpression) {
      ctor = _splitConstructorName(expr.constructorName).$2;
      args = expr.argumentList.arguments;
    } else if (expr is MethodInvocation) {
      ctor = expr.methodName.name;
      args = expr.argumentList.arguments;
    }
    if (args != null) {
      if (ctor == 'all' && args.isNotEmpty) {
        return SplashEdgeInsets.all(
          _evalDouble(args.first.argumentExpression, scope) ?? 0,
        );
      }
      if (ctor == 'symmetric') {
        var h = 0.0;
        var v = 0.0;
        for (final a in args) {
          if (a is NamedArgument) {
            if (a.name.lexeme == 'horizontal') {
              h = _evalDouble(a.argumentExpression, scope) ?? 0;
            } else if (a.name.lexeme == 'vertical') {
              v = _evalDouble(a.argumentExpression, scope) ?? 0;
            }
          }
        }
        return SplashEdgeInsets.symmetric(horizontal: h, vertical: v);
      }
    }
    return const SplashEdgeInsets();
  }

  /// Splits [cn] into `(typeName, namedCtor)` even when unresolved AST parses
  /// `const Class.named(...)` as an import prefix on [NamedType].
  (String, String?) _splitConstructorName(ConstructorName cn) {
    final prefix = cn.type.importPrefix?.name.lexeme;
    if (prefix != null && cn.name == null) {
      return (prefix, cn.type.name.lexeme);
    }
    return (cn.type.name.lexeme, cn.name?.name);
  }

  static const Object _dynamicProgress = Object();

  bool _exprUsesDynamicProgress(Expression expr, Map<String, Object?> scope) {
    var found = false;
    void scan(AstNode node) {
      if (found) return;
      if (node is SimpleIdentifier && scope[node.name] == _dynamicProgress) {
        found = true;
        return;
      }
      for (final child in node.childEntities) {
        if (child is AstNode) scan(child);
      }
    }

    scan(expr);
    return found;
  }

  bool _isPercentTextExpr(Expression expr) {
    if (expr is! StringInterpolation) return false;
    final src = expr.toSource();
    if (!src.contains('%')) return false;
    return RegExp(r'\b(percent|progress|value|loading)\b').hasMatch(src);
  }

  Expression? _extractBuilderBody(
    Expression? builderExpr,
    Map<String, Object?> scope,
  ) {
    if (builderExpr is! FunctionExpression) return null;
    final params = builderExpr.parameters?.parameters;
    if (params != null && params.length >= 2) {
      final pName = params[1].name?.lexeme;
      if (pName != null && pName != '_' && pName != '__') {
        scope[pName] = _dynamicProgress;
      }
    }
    final body = builderExpr.body;
    if (body is ExpressionFunctionBody) return body.expression;
    if (body is BlockFunctionBody) {
      for (final stmt in body.block.statements) {
        if (stmt is VariableDeclarationStatement) {
          for (final v in stmt.variables.variables) {
            if (v.initializer != null &&
                _exprUsesDynamicProgress(v.initializer!, scope)) {
              scope[v.name.lexeme] = _dynamicProgress;
            }
          }
        } else if (stmt is ReturnStatement) {
          return stmt.expression;
        }
      }
    }
    return null;
  }

  double _evalBorderRadius(Expression expr, Map<String, Object?> scope) {
    if (expr is MethodInvocation &&
        expr.methodName.name == 'circular' &&
        expr.argumentList.arguments.isNotEmpty) {
      return _evalDouble(
            expr.argumentList.arguments.first.argumentExpression,
            scope,
          ) ??
          0;
    }
    return 0;
  }

  ({double x, double y}) _evalBlurSigma(
    Expression? expr,
    Map<String, Object?> scope,
  ) {
    var x = 16.0;
    var y = 16.0;
    if (expr is MethodInvocation) {
      for (final arg in expr.argumentList.arguments) {
        if (arg is NamedArgument) {
          if (arg.name.lexeme == 'sigmaX') {
            x = _evalDouble(arg.argumentExpression, scope) ?? 16.0;
          } else if (arg.name.lexeme == 'sigmaY') {
            y = _evalDouble(arg.argumentExpression, scope) ?? 16.0;
          }
        }
      }
    }
    return (x: x, y: y);
  }

  SplashNode _evalAppBar(Expression expr, Map<String, Object?> scope) {
    final args = _invocationArgs(expr);
    SplashNode titleNode = const SizedBoxNode();
    if (args != null) {
      for (final arg in args) {
        if (arg is NamedArgument && arg.name.lexeme == 'title') {
          final evaluated = _evalWidget(arg.argumentExpression, scope);
          if (evaluated is TextNode) {
            titleNode = TextNode(
              text: evaluated.text,
              style: SplashTextStyle(
                fontSize: 22,
                color: const SplashColor(0xFF1D1B20),
                height: 28 / 22,
                fontFamily: evaluated.style.fontFamily,
              ),
            );
          } else {
            titleNode = evaluated;
          }
        }
      }
    }
    return SafeAreaNode(
      child: PaddingNode(
        padding: const SplashEdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: AlignNode(alignment: 'centerLeft', child: titleNode),
      ),
    );
  }

  String? _readChannelNameFromYaml() {
    final yamlFile =
        File(p.join(projectRoot, 'flutter_custom_native_splash.yaml'));
    if (!yamlFile.existsSync()) return null;
    final doc = loadYaml(yamlFile.readAsStringSync());
    if (doc is YamlMap && doc['channel_name'] is String) {
      return doc['channel_name'] as String;
    }
    return null;
  }

  SplashTextStyle _evalTextStyle(Expression expr, Map<String, Object?> scope) {
    final src = expr.toSource();
    if (src.startsWith('Theme.of(context).textTheme.')) {
      final token = src.split('.').last;
      return switch (token) {
        'displaySmall' => const SplashTextStyle(
            fontSize: 36,
            color: SplashColor(0xFF1D1B20),
            height: 44 / 36,
          ),
        'headlineMedium' => const SplashTextStyle(
            fontSize: 28,
            color: SplashColor(0xFF1D1B20),
            height: 36 / 28,
          ),
        'titleLarge' => const SplashTextStyle(
            fontSize: 22,
            color: SplashColor(0xFF1D1B20),
            height: 28 / 22,
          ),
        'bodySmall' => const SplashTextStyle(
            fontSize: 12,
            color: SplashColor(0xFF1D1B20),
            height: 16 / 12,
            letterSpacing: 0.4,
          ),
        'labelLarge' => const SplashTextStyle(
            fontSize: 14,
            fontWeight: 500,
            color: SplashColor(0xFF1D1B20),
            height: 20 / 14,
            letterSpacing: 0.1,
          ),
        _ => const SplashTextStyle(
            color: SplashColor(0xFF1D1B20),
            height: 20 / 14,
            letterSpacing: 0.25,
          ),
      };
    }
    var fontSize = 14.0;
    var fontWeight = 400;
    var color = const SplashColor(0xFF111827);
    var height = _inheritedTextHeight();
    String? fontFamily;
    var letterSpacing = _materialDepth > 0 ? 0.25 : null;
    final args = expr is InstanceCreationExpression
        ? expr.argumentList.arguments
        : (expr is MethodInvocation ? expr.argumentList.arguments : null);
    if (args != null) {
      for (final arg in args) {
        if (arg is! NamedArgument) continue;
        final name = arg.name.lexeme;
        if (name == 'fontSize') {
          fontSize = _evalDouble(arg.argumentExpression, scope) ?? 14.0;
        } else if (name == 'color') {
          color = _evalColor(arg.argumentExpression, scope);
        } else if (name == 'height') {
          height = _evalDouble(arg.argumentExpression, scope);
        } else if (name == 'letterSpacing') {
          letterSpacing = _evalDouble(arg.argumentExpression, scope);
        } else if (name == 'fontFamily') {
          fontFamily = _evalExpr(arg.argumentExpression, scope)?.toString();
        } else if (name == 'fontWeight') {
          final match = RegExp(r'w(\d{3})')
              .firstMatch(arg.argumentExpression.toSource());
          if (match != null) fontWeight = int.parse(match.group(1)!);
        }
      }
    }
    return SplashTextStyle(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
      fontFamily: fontFamily ?? _inheritedFontFamily(),
      letterSpacing: letterSpacing,
    );
  }
}

class _BodyMediumFinder extends RecursiveAstVisitor<void> {
  Expression? found;

  @override
  void visitNamedArgument(NamedArgument node) {
    if (found == null && node.name.lexeme == 'bodyMedium') {
      found = node.argumentExpression;
      return;
    }
    super.visitNamedArgument(node);
  }
}
