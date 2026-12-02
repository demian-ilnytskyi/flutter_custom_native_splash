// Generated Swift UIKit lines naturally exceed 80 columns.
// ignore_for_file: lines_longer_than_80_chars, cascade_invocations

import 'package:flutter_custom_native_splash/src/asset_copier.dart';
import 'package:flutter_custom_native_splash/src/config.dart';
import 'package:flutter_custom_native_splash/src/splash_ir.dart';

/// Renders a [SplashScreenIr] tree into Swift `SplashViewController` UIKit code.
abstract final class IosIrRenderer {
  static String buildAppDelegateSwift({
    required SplashConfig config,
    required SplashScreenIr ir,
    required AssetMapping assets,
    Map<String, ({SplashScreenIr ir, AssetMapping assets})>? flavorIrs,
  }) {
    final bg = _uiColor(ir.backgroundColor);
    final minSec = (config.minDurationMs / 1000.0).toStringAsFixed(3);
    final maxSec = (config.maxTimeoutMs / 1000.0).toStringAsFixed(3);
    final animSec = (config.progressAnimMs / 1000.0).toStringAsFixed(3);

    final setupMethods = StringBuffer();
    String setupBody;
    if (flavorIrs == null || flavorIrs.length <= 1) {
      final buf = StringBuffer();
      _SwiftEmitContext(assets: assets, buf: buf)
          .emitNode(ir.root, parentVar: 'view', isRoot: true);
      setupBody = '    view.backgroundColor = $bg\n$buf';
    } else {
      final dispatch = StringBuffer();
      dispatch.writeln(
        '    let bid = (Bundle.main.bundleIdentifier ?? "").lowercased()',
      );
      var firstIf = true;
      String? defaultFn;
      for (final entry in flavorIrs.entries) {
        final fnName =
            'setupUI_${entry.key.replaceAll(RegExp('[^a-zA-Z0-9_]'), '_')}';
        final fBuf = StringBuffer();
        _SwiftEmitContext(assets: entry.value.assets, buf: fBuf)
            .emitNode(entry.value.ir.root, parentVar: 'view', isRoot: true);
        setupMethods.writeln('  private func $fnName() {');
        setupMethods.writeln(
          '    view.backgroundColor = ${_uiColor(entry.value.ir.backgroundColor)}',
        );
        setupMethods.write(fBuf.toString());
        setupMethods.writeln('  }\n');

        if (entry.key == 'default' || entry.key == 'general') {
          defaultFn = fnName;
        } else {
          final kw = firstIf ? 'if' : 'else if';
          firstIf = false;
          dispatch.writeln(
            '    $kw bid.contains("${entry.key.toLowerCase()}") { $fnName() }',
          );
        }
        defaultFn ??= fnName;
      }
      if (!firstIf) {
        dispatch.writeln('    else { $defaultFn() }');
      } else {
        dispatch.writeln('    $defaultFn()');
      }
      setupBody = dispatch.toString();
    }

    return '''
import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
  var flutterEngine: FlutterEngine?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    let engine = FlutterEngine(name: "splash_engine")
    engine.run()
    GeneratedPluginRegistrant.register(with: engine)
    self.flutterEngine = engine
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}

class SceneDelegate: UIResponder, UIWindowSceneDelegate {
  var window: UIWindow?

  func scene(
    _ scene: UIScene,
    willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions
  ) {
    guard let windowScene = scene as? UIWindowScene else { return }
    let window = UIWindow(windowScene: windowScene)
    let splashVC = SplashViewController()
    window.rootViewController = splashVC
    self.window = window
    window.makeKeyAndVisible()
  }
}

class SplashViewController: UIViewController {
  private var progressTrackView: UIView?
  private var progressFillView: UIView?
  private var progressWidthConstraint: NSLayoutConstraint?
  private var percentLabel: UILabel?

  private var currentProgress: CGFloat = 0
  private var lastSentPercent: Int = -1
  private var minDurationElapsed = false
  private var flutterReady = false
  private var hasTransitioned = false
  private var channel: FlutterMethodChannel?

  private let minDuration: TimeInterval = $minSec
  private let maxTimeout: TimeInterval = $maxSec
  private let progressAnimDuration: TimeInterval = $animSec

  override func viewDidLoad() {
    super.viewDidLoad()
    setupUI()
    setupChannel()
    DispatchQueue.main.asyncAfter(deadline: .now() + minDuration) { [weak self] in
      self?.minDurationElapsed = true
      self?.tryTransition()
    }
    DispatchQueue.main.asyncAfter(deadline: .now() + maxTimeout) { [weak self] in
      self?.forceTransition()
    }
  }

  override func viewDidAppear(_ animated: Bool) {
    super.viewDidAppear(animated)
    if currentProgress == 0 {
      animateProgress(to: 0.85, duration: 4.0)
    }
  }

  private func setupUI() {
$setupBody  }

$setupMethods  private func setupChannel() {
    guard let appDelegate = UIApplication.shared.delegate as? AppDelegate,
          let engine = appDelegate.flutterEngine else { return }
    channel = FlutterMethodChannel(
      name: "${config.channelName}",
      binaryMessenger: engine.binaryMessenger
    )
    channel?.setMethodCallHandler { [weak self] call, result in
      if call.method == "setProgress", let value = call.arguments as? Int {
        DispatchQueue.main.async {
          self?.updateProgress(value)
          result(nil)
        }
      } else if call.method == "hideSplash" {
        DispatchQueue.main.async {
          self?.flutterReady = true
          self?.tryTransition()
          result(nil)
        }
      } else {
        result(FlutterMethodNotImplemented)
      }
    }
  }

  private func animateProgress(to target: CGFloat, duration: TimeInterval) {
    let clamped = max(0, min(1, target))
    guard clamped > currentProgress else { return }
    currentProgress = clamped
    let pct = Int(clamped * 100)
    percentLabel?.text = "\\(pct)%"
    if pct != lastSentPercent {
      lastSentPercent = pct
      channel?.invokeMethod("onProgress", arguments: pct)
    }
    if let track = progressTrackView, let widthConstraint = progressWidthConstraint {
      widthConstraint.constant = track.bounds.width * currentProgress
      UIView.animate(withDuration: duration, delay: 0, options: .curveEaseOut) {
        self.view.layoutIfNeeded()
      }
    }
  }

  private func updateProgress(_ percent: Int) {
    let clamped = max(0, min(100, percent))
    animateProgress(to: CGFloat(clamped) / 100.0, duration: progressAnimDuration)
  }

  private func tryTransition() {
    guard minDurationElapsed && flutterReady && !hasTransitioned else { return }
    hasTransitioned = true
    animateProgress(to: 1.0, duration: 0.22)
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.22) { [weak self] in
      self?.transitionToFlutter()
    }
  }

  private func forceTransition() {
    guard !hasTransitioned else { return }
    transitionToFlutter()
  }

  private func transitionToFlutter() {
    hasTransitioned = true
    guard let appDelegate = UIApplication.shared.delegate as? AppDelegate,
          let engine = appDelegate.flutterEngine,
          let window = view.window else { return }
    let flutterVC = FlutterViewController(engine: engine, nibName: nil, bundle: nil)
    UIView.transition(
      with: window,
      duration: 0.3,
      options: .transitionCrossDissolve,
      animations: { window.rootViewController = flutterVC }
    )
  }
}
''';
  }

  static String _uiColor(SplashColor c) =>
      'UIColor(red: ${c.red} / 255.0, green: ${c.green} / 255.0, '
      'blue: ${c.blue} / 255.0, alpha: ${c.alphaFraction.toStringAsFixed(3)})';
}

class _SwiftEmitContext {
  _SwiftEmitContext({required this.assets, required this.buf});

  final AssetMapping assets;
  final StringBuffer buf;
  int _counter = 0;

  String _nextVar(String prefix) => '$prefix${_counter++}';

  void emitNode(
    SplashNode node, {
    required String parentVar,
    bool isRoot = false,
    bool fillParent = false,
    bool isArranged = false,
  }) {
    switch (node) {
      case SafeAreaNode(:final child):
        if (child != null) {
          emitNode(child,
              parentVar: parentVar, isRoot: isRoot, fillParent: true);
        }
      case CenterNode(:final child):
        if (child != null) {
          final v = emitNodeAndReturnVar(child, parentVar: parentVar);
          if (v != null) {
            buf.writeln(
              '    NSLayoutConstraint.activate(['
              '$v.centerXAnchor.constraint(equalTo: $parentVar.centerXAnchor), '
              '$v.centerYAnchor.constraint(equalTo: $parentVar.centerYAnchor)])',
            );
          }
        }
      case AlignNode(:final child):
        if (child != null) {
          emitNode(child, parentVar: parentVar);
        }
      case ExpandedNode(:final child):
        if (child == null) return;
        if (isArranged) {
          final v = _nextVar('exp');
          buf.writeln('    let $v = UIView()');
          buf.writeln(
              '    $v.translatesAutoresizingMaskIntoConstraints = false');
          buf.writeln(
            '    $v.setContentHuggingPriority(.defaultLow, for: .vertical)',
          );
          buf.writeln(
            '    $v.setContentHuggingPriority(.defaultLow, for: .horizontal)',
          );
          _attach(v, parentVar, isArranged: true);
          emitNode(child, parentVar: v, fillParent: child is! CenterNode);
        } else {
          emitNode(child, parentVar: parentVar, fillParent: true);
        }
      case PaddingNode(:final padding, :final child):
        final v = _nextVar('pad');
        buf.writeln('    let $v = UIView()');
        buf.writeln('    $v.translatesAutoresizingMaskIntoConstraints = false');
        _attach(v, parentVar, fillParent: fillParent, isArranged: isArranged);
        if (child != null) {
          final cv = emitNodeAndReturnVar(child, parentVar: v);
          if (cv != null) {
            buf.writeln(
              '    NSLayoutConstraint.activate(['
              '$cv.leadingAnchor.constraint(equalTo: $v.leadingAnchor, constant: ${padding.left}), '
              '$cv.trailingAnchor.constraint(equalTo: $v.trailingAnchor, constant: -${padding.right}), '
              '$cv.topAnchor.constraint(equalTo: $v.topAnchor, constant: ${padding.top}), '
              '$cv.bottomAnchor.constraint(equalTo: $v.bottomAnchor, constant: -${padding.bottom})])',
            );
          }
        }
      case StackNode(:final children):
        final v = _nextVar('stack');
        buf.writeln('    let $v = UIView()');
        buf.writeln('    $v.translatesAutoresizingMaskIntoConstraints = false');
        _attach(v, parentVar, fillParent: isRoot || fillParent);
        for (final c in children) {
          emitNode(c, parentVar: v, fillParent: c is ImageAssetNode);
        }
      case PositionedNode(:final child):
        final v = emitNodeAndReturnVar(child, parentVar: parentVar);
        if (v != null) {
          final constraints = <String>[];
          if (node.left != null) {
            constraints.add(
              '$v.leadingAnchor.constraint(equalTo: $parentVar.leadingAnchor, constant: ${node.left})',
            );
          }
          if (node.right != null) {
            constraints.add(
              '$v.trailingAnchor.constraint(equalTo: $parentVar.trailingAnchor, constant: -${node.right})',
            );
          }
          if (node.top != null) {
            final anchor = node.usesSafeTop
                ? '$parentVar.safeAreaLayoutGuide.topAnchor'
                : '$parentVar.topAnchor';
            constraints.add(
              '$v.topAnchor.constraint(equalTo: $anchor, constant: ${node.top})',
            );
          } else if (node.topRelativeToHeight != null) {
            constraints.add(
              'NSLayoutConstraint(item: $v, attribute: .top, relatedBy: .equal, '
              'toItem: $parentVar, attribute: .bottom, '
              'multiplier: ${node.topRelativeToHeight}, constant: ${node.topOffset})',
            );
          }
          if (node.bottom != null) {
            final anchor = node.usesSafeBottom
                ? '$parentVar.safeAreaLayoutGuide.bottomAnchor'
                : '$parentVar.bottomAnchor';
            constraints.add(
              '$v.bottomAnchor.constraint(equalTo: $anchor, constant: -${node.bottom})',
            );
          }
          if (constraints.isNotEmpty) {
            buf.writeln(
                '    NSLayoutConstraint.activate([${constraints.join(', ')}])');
          }
          _lastCreatedVar = v;
        }
      case ColumnNode(:final children):
        _emitStackView(
          axis: '.vertical',
          children: children,
          parentVar: parentVar,
          fillParent: fillParent,
        );
      case RowNode(:final children):
        _emitStackView(
          axis: '.horizontal',
          children: children,
          parentVar: parentVar,
          fillParent: fillParent,
        );
      case ClipRRectNode(:final borderRadius, :final child):
        final v = _nextVar('clip');
        buf.writeln('    let $v = UIView()');
        buf.writeln('    $v.translatesAutoresizingMaskIntoConstraints = false');
        buf.writeln('    $v.layer.cornerRadius = $borderRadius');
        buf.writeln('    $v.clipsToBounds = true');
        _attach(v, parentVar, fillParent: fillParent);
        if (child != null) emitNode(child, parentVar: v, fillParent: true);
        _lastCreatedVar = v;
      case BlurNode(:final child):
        final v = _nextVar('blur');
        buf.writeln(
          '    let $v = UIVisualEffectView(effect: UIBlurEffect(style: .systemUltraThinMaterialLight))',
        );
        buf.writeln('    $v.translatesAutoresizingMaskIntoConstraints = false');
        _attach(v, parentVar, fillParent: true);
        if (child != null) {
          emitNode(child, parentVar: '$v.contentView', fillParent: true);
        }
        _lastCreatedVar = v;
      case DecoratedBoxNode(:final color, :final borderRadius, :final child):
        final v = _nextVar('box');
        buf.writeln('    let $v = UIView()');
        buf.writeln('    $v.translatesAutoresizingMaskIntoConstraints = false');
        if (color != null) {
          buf.writeln(
              '    $v.backgroundColor = ${IosIrRenderer._uiColor(color)}');
        }
        if (borderRadius > 0) {
          buf.writeln('    $v.layer.cornerRadius = $borderRadius');
          buf.writeln('    $v.clipsToBounds = true');
        }
        _attach(v, parentVar, fillParent: fillParent);
        if (child != null) emitNode(child, parentVar: v, fillParent: true);
        _lastCreatedVar = v;
      case SizedBoxNode(:final width, :final height, :final child):
        final v = _nextVar('sized');
        buf.writeln('    let $v = UIView()');
        buf.writeln('    $v.translatesAutoresizingMaskIntoConstraints = false');
        _attach(v, parentVar, fillParent: fillParent);
        if (width != null) {
          buf.writeln(
              '    $v.widthAnchor.constraint(equalToConstant: $width).isActive = true');
        }
        if (height != null) {
          buf.writeln(
              '    $v.heightAnchor.constraint(equalToConstant: $height).isActive = true');
        }
        if (child != null) emitNode(child, parentVar: v, fillParent: true);
        _lastCreatedVar = v;
      case ImageAssetNode(
          :final assetPath,
          :final width,
          :final height,
          :final fit
        ):
        final v = _nextVar('img');
        final name = assets.iosNames[assetPath] ?? 'LaunchImage';
        final mode = fit == 'cover' ? '.scaleAspectFill' : '.scaleAspectFit';
        buf.writeln('    let $v = UIImageView(image: UIImage(named: "$name"))');
        buf.writeln('    $v.translatesAutoresizingMaskIntoConstraints = false');
        buf.writeln('    $v.contentMode = $mode');
        buf.writeln('    $v.clipsToBounds = true');
        _attach(v, parentVar, fillParent: fillParent);
        if (width != null) {
          buf.writeln(
              '    $v.widthAnchor.constraint(equalToConstant: $width).isActive = true');
        }
        if (height != null) {
          buf.writeln(
              '    $v.heightAnchor.constraint(equalToConstant: $height).isActive = true');
        }
      case SvgAssetNode(:final assetPath, :final width, :final height):
        final v = _nextVar('svg');
        final name = assets.iosNames[assetPath] ?? 'LaunchImage';
        buf.writeln('    let $v = UIImageView(image: UIImage(named: "$name"))');
        buf.writeln('    $v.translatesAutoresizingMaskIntoConstraints = false');
        buf.writeln('    $v.contentMode = .scaleAspectFit');
        _attach(v, parentVar);
        buf.writeln(
            '    $v.widthAnchor.constraint(equalToConstant: ${width ?? 24}).isActive = true');
        buf.writeln(
            '    $v.heightAnchor.constraint(equalToConstant: ${height ?? 24}).isActive = true');
      case TextNode(:final text, :final style, :final textAlign):
        final v = _nextVar('lbl');
        final escaped = text.replaceAll('"', r'\"');
        final weight = _swiftFontWeight(style.fontWeight);
        final align = textAlign.contains('center') ? '.center' : '.left';
        buf.writeln('    let $v = UILabel()');
        buf.writeln('    $v.translatesAutoresizingMaskIntoConstraints = false');
        buf.writeln('    $v.text = "$escaped"');
        buf.writeln('    $v.textAlignment = $align');
        buf.writeln('    $v.numberOfLines = 0');
        buf.writeln(
            '    $v.textColor = ${IosIrRenderer._uiColor(style.color)}');
        buf.writeln(
            '    $v.font = .systemFont(ofSize: ${style.fontSize}, weight: $weight)');
        _attach(v, parentVar);
      case ProgressBarNode(
          :final trackColor,
          :final fillColor,
          :final height,
          :final borderRadius
        ):
        final track = _nextVar('track');
        final fill = _nextVar('fill');
        buf.writeln('    let $track = UIView()');
        buf.writeln(
            '    $track.translatesAutoresizingMaskIntoConstraints = false');
        buf.writeln(
            '    $track.backgroundColor = ${IosIrRenderer._uiColor(trackColor)}');
        buf.writeln('    $track.layer.cornerRadius = $borderRadius');
        buf.writeln('    $track.clipsToBounds = true');
        _attach(track, parentVar);
        buf.writeln(
            '    $track.heightAnchor.constraint(equalToConstant: $height).isActive = true');
        buf.writeln(
            '    $track.leadingAnchor.constraint(equalTo: $parentVar.leadingAnchor).isActive = true');
        buf.writeln(
            '    $track.trailingAnchor.constraint(equalTo: $parentVar.trailingAnchor).isActive = true');
        buf.writeln('    let $fill = UIView()');
        buf.writeln(
            '    $fill.translatesAutoresizingMaskIntoConstraints = false');
        buf.writeln(
            '    $fill.backgroundColor = ${IosIrRenderer._uiColor(fillColor)}');
        buf.writeln('    $fill.layer.cornerRadius = $borderRadius');
        buf.writeln('    $track.addSubview($fill)');
        buf.writeln(
            '    let wConstraint = $fill.widthAnchor.constraint(equalToConstant: 0)');
        buf.writeln('    NSLayoutConstraint.activate(['
            '$fill.leadingAnchor.constraint(equalTo: $track.leadingAnchor), '
            '$fill.topAnchor.constraint(equalTo: $track.topAnchor), '
            '$fill.bottomAnchor.constraint(equalTo: $track.bottomAnchor), '
            'wConstraint])');
        buf.writeln('    self.progressTrackView = $track');
        buf.writeln('    self.progressFillView = $fill');
        buf.writeln('    self.progressWidthConstraint = wConstraint');
      case PercentTextNode(:final color, :final fontSize):
        final v = _nextVar('pct');
        buf.writeln('    let $v = UILabel()');
        buf.writeln('    $v.translatesAutoresizingMaskIntoConstraints = false');
        buf.writeln('    $v.text = "0%"');
        buf.writeln('    $v.textAlignment = .center');
        buf.writeln('    $v.textColor = ${IosIrRenderer._uiColor(color)}');
        buf.writeln(
            '    $v.font = .monospacedDigitSystemFont(ofSize: $fontSize, weight: .medium)');
        _attach(v, parentVar);
        buf.writeln('    self.percentLabel = $v');
    }
  }

  String? emitNodeAndReturnVar(SplashNode node, {required String parentVar}) {
    final before = _counter;
    emitNode(node, parentVar: parentVar);
    if (_counter == before) return null;
    // Create wrapper container only when needed; for direct child, return last container
    return _lastCreatedVar;
  }

  String? _lastCreatedVar;

  void _emitStackView({
    required String axis,
    required List<SplashNode> children,
    required String parentVar,
    required bool fillParent,
  }) {
    final v = _nextVar('stackView');
    buf.writeln('    let $v = UIStackView()');
    buf.writeln('    $v.translatesAutoresizingMaskIntoConstraints = false');
    buf.writeln('    $v.axis = $axis');
    buf.writeln('    $v.alignment = .fill');
    _attach(v, parentVar, fillParent: fillParent);
    for (final c in children) {
      emitNode(c, parentVar: v, isArranged: true);
    }
    _lastCreatedVar = v;
  }

  void _attach(
    String childVar,
    String parentVar, {
    bool fillParent = false,
    bool isArranged = false,
  }) {
    _lastCreatedVar = childVar;
    if (parentVar.startsWith('stackView')) {
      buf.writeln('    $parentVar.addArrangedSubview($childVar)');
    } else {
      buf.writeln('    $parentVar.addSubview($childVar)');
    }
    if (fillParent && !isArranged && !parentVar.startsWith('stackView')) {
      buf.writeln(
        '    NSLayoutConstraint.activate(['
        '$childVar.leadingAnchor.constraint(equalTo: $parentVar.leadingAnchor), '
        '$childVar.trailingAnchor.constraint(equalTo: $parentVar.trailingAnchor), '
        '$childVar.topAnchor.constraint(equalTo: $parentVar.topAnchor), '
        '$childVar.bottomAnchor.constraint(equalTo: $parentVar.bottomAnchor)])',
      );
    }
  }

  static String _swiftFontWeight(int weight) {
    if (weight >= 700) return '.bold';
    if (weight >= 600) return '.semibold';
    if (weight >= 500) return '.medium';
    return '.regular';
  }
}
