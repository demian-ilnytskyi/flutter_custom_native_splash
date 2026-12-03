// Generated Swift UIKit lines naturally exceed 80 columns.
// ignore_for_file: lines_longer_than_80_chars, cascade_invocations

import 'dart:math' as math;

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
  private var targetProgress: CGFloat = 0.85
  private var lastTickTime: CFTimeInterval = 0
  private var displayLink: CADisplayLink?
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
    startProgressTicker()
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

  private func startProgressTicker() {
    guard displayLink == nil else { return }
    lastTickTime = CACurrentMediaTime()
    let link = CADisplayLink(target: self, selector: #selector(tickProgress(_:)))
    link.add(to: .main, forMode: .common)
    displayLink = link
  }

  @objc private func tickProgress(_ link: CADisplayLink) {
    let now = CACurrentMediaTime()
    let dt = CGFloat(min(0.05, max(0.001, now - lastTickTime)))
    lastTickTime = now
    if currentProgress < targetProgress {
      let rate: CGFloat = flutterReady ? 10.0 : 1.4
      let step = (targetProgress - currentProgress) * (1.0 - exp(-rate * dt))
      let minStep = (flutterReady ? 0.45 : 0.09) * dt
      currentProgress = min(targetProgress, currentProgress + max(step, minStep))
      let pct = Int(currentProgress * 100)
      percentLabel?.text = "\\(pct)%"
      if pct != lastSentPercent {
        lastSentPercent = pct
        channel?.invokeMethod("onProgress", arguments: pct)
      }
    }
    if let track = progressTrackView, let widthConstraint = progressWidthConstraint {
      widthConstraint.constant = track.bounds.width * currentProgress
    }
    if minDurationElapsed && flutterReady && !hasTransitioned && currentProgress >= 0.995 {
      currentProgress = 1.0
      percentLabel?.text = "100%"
      if let track = progressTrackView, let widthConstraint = progressWidthConstraint {
        widthConstraint.constant = track.bounds.width
      }
      if lastSentPercent != 100 {
        lastSentPercent = 100
        channel?.invokeMethod("onProgress", arguments: 100)
      }
      transitionToFlutter()
    }
  }

  private func updateProgress(_ percent: Int) {
    let clamped = CGFloat(max(0, min(100, percent))) / 100.0
    if clamped > targetProgress {
      targetProgress = clamped
    }
  }

  private func tryTransition() {
    if flutterReady {
      targetProgress = 1.0
    }
    if minDurationElapsed && flutterReady && !hasTransitioned &&
        (progressTrackView == nil || currentProgress >= 0.995) {
      transitionToFlutter()
    }
  }

  private func forceTransition() {
    guard !hasTransitioned else { return }
    transitionToFlutter()
  }

  private func transitionToFlutter() {
    hasTransitioned = true
    displayLink?.invalidate()
    displayLink = nil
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

  deinit {
    displayLink?.invalidate()
  }
}
''';
  }

  static String _uiColor(SplashColor c) =>
      'UIColor(red: ${c.red} / 255.0, green: ${c.green} / 255.0, '
      'blue: ${c.blue} / 255.0, alpha: ${c.alphaFraction.toStringAsFixed(3)})';

  /// Renders [ir] into a static `LaunchScreen.storyboard` XML representing the
  /// exact 0% initial state before Swift `SplashViewController` takes over.
  static String buildLaunchScreenStoryboard({
    required SplashScreenIr ir,
    required AssetMapping assets,
  }) {
    final sb = _StoryboardEmitContext(assets: assets);
    const rootId = 'Ze5-6b-2t3';
    final rootXml = sb.renderChildren([ir.root], superId: rootId);
    final bgColor = _sbColorAttr('backgroundColor', ir.backgroundColor);
    final resXml = sb.usedImages
        .map((n) => '        <image name="$n" width="100" height="100"/>')
        .join('\n');
    final allConstraints = sb.constraints.join('\n');
    return '''
<?xml version="1.0" encoding="UTF-8"?>
<document type="com.apple.InterfaceBuilder3.CocoaTouch.Storyboard.XIB" version="3.0" toolsVersion="21507" targetRuntime="iOS.CocoaTouch" propertyAccessControl="none" useAutolayout="YES" launchScreen="YES" useTraitCollections="YES" useSafeAreas="YES" colorMatched="YES" initialViewController="01J-lp-oVM">
    <device id="retina6_12" orientation="portrait" appearance="light"/>
    <dependencies>
        <deployment identifier="iOS"/>
        <plugIn identifier="com.apple.InterfaceBuilder.IBCocoaTouchPlugin" version="21505"/>
        <capability name="Safe area layout guides" minToolsVersion="9.0"/>
        <capability name="documents saved in the Xcode 8 format" minToolsVersion="8.0"/>
    </dependencies>
    <scenes>
        <scene sceneID="EHf-IW-A2E">
            <objects>
                <viewController id="01J-lp-oVM" sceneMemberID="viewController">
                    <view key="view" contentMode="scaleToFill" id="$rootId">
                        <rect key="frame" x="0.0" y="0.0" width="393" height="852"/>
                        <autoresizingMask key="autoresizingMask" widthSizable="YES" heightSizable="YES"/>
                        <subviews>
$rootXml
                        </subviews>
                        <viewLayoutGuide key="safeArea" id="Bcu-3y-fUS"/>
                        $bgColor
                        <constraints>
$allConstraints
                        </constraints>
                    </view>
                </viewController>
                <placeholder placeholderIdentifier="IBFirstResponder" id="iYj-Kq-Ea1" userLabel="First Responder" sceneMemberID="firstResponder"/>
            </objects>
            <point key="canvasLocation" x="53" y="375"/>
        </scene>
    </scenes>
    <resources>
$resXml
    </resources>
</document>
''';
  }
}

String _sbColorAttr(String key, SplashColor c) =>
    '<color key="$key" red="${(c.red / 255.0).toStringAsFixed(6)}" '
    'green="${(c.green / 255.0).toStringAsFixed(6)}" '
    'blue="${(c.blue / 255.0).toStringAsFixed(6)}" '
    'alpha="${c.alphaFraction.toStringAsFixed(3)}" '
    'colorSpace="custom" customColorSpace="sRGB"/>';

class _StoryboardEmitContext {
  _StoryboardEmitContext({required this.assets});

  final AssetMapping assets;
  final List<String> constraints = [];
  final Set<String> usedImages = {};
  int _counter = 0;

  String _nextId() => 'SBV-${(_counter++).toString().padLeft(4, '0')}';

  String renderChildren(
    List<SplashNode> nodes, {
    required String superId,
    bool inStack = false,
  }) =>
      nodes
          .map((n) => _renderNode(n, superId: superId, inStack: inStack))
          .where((s) => s.isNotEmpty)
          .join('\n');

  String _renderNode(
    SplashNode node, {
    required String superId,
    bool inStack = false,
    bool fill = false,
  }) {
    switch (node) {
      case SafeAreaNode(:final child):
      case ExpandedNode(:final child):
      case CenterNode(:final child):
      case AlignNode(:final child):
      case ClipRRectNode(:final child):
      case BlurNode(:final child):
        if (child == null) return '';
        return _renderNode(child,
            superId: superId, inStack: inStack, fill: true);
      case PaddingNode(:final padding, :final child):
        if (child == null) return '';
        final id = _nextId();
        final inner = _renderNode(child, superId: id);
        if (fill && !inStack) _pinEdges(id, superId);
        if (inStack) _pinHorizontal(id, superId);
        return '''
<view contentMode="scaleToFill" translatesAutoresizingMaskIntoConstraints="NO" id="$id">
  <subviews>$inner</subviews>
  <constraints>
    <constraint firstItem="${_lastId ?? id}" firstAttribute="leading" secondItem="$id" secondAttribute="leading" constant="${padding.left}" id="c-l-$id"/>
    <constraint firstItem="$id" firstAttribute="trailing" secondItem="${_lastId ?? id}" secondAttribute="trailing" constant="${padding.right}" id="c-r-$id"/>
    <constraint firstItem="${_lastId ?? id}" firstAttribute="top" secondItem="$id" secondAttribute="top" constant="${padding.top}" id="c-t-$id"/>
    <constraint firstItem="$id" firstAttribute="bottom" secondItem="${_lastId ?? id}" secondAttribute="bottom" constant="${padding.bottom}" id="c-b-$id"/>
  </constraints>
</view>'''
            .also((_) => _lastId = id);
      case StackNode(:final children):
        final id = _nextId();
        final inner = children
            .map(
              (c) => _renderNode(
                c,
                superId: id,
                fill: c is! PositionedNode,
              ),
            )
            .join('\n');
        if (!inStack) _pinEdges(id, superId);
        _lastId = id;
        return '<view contentMode="scaleToFill" translatesAutoresizingMaskIntoConstraints="NO" id="$id"><subviews>$inner</subviews></view>';
      case PositionedNode(:final child):
        final xml = _renderNode(child, superId: superId);
        final cid = _lastId;
        if (cid != null) {
          if (node.left != null) {
            constraints.add(
              '<constraint firstItem="$cid" firstAttribute="leading" secondItem="$superId" secondAttribute="leading" constant="${node.left}" id="pl-$cid"/>',
            );
          }
          if (node.right != null) {
            constraints.add(
              '<constraint firstItem="$superId" firstAttribute="trailing" secondItem="$cid" secondAttribute="trailing" constant="${node.right}" id="pr-$cid"/>',
            );
          }
          if (node.top != null) {
            final target = node.usesSafeTop ? 'Bcu-3y-fUS' : superId;
            constraints.add(
              '<constraint firstItem="$cid" firstAttribute="top" secondItem="$target" secondAttribute="top" constant="${node.top}" id="pt-$cid"/>',
            );
          } else if (node.topRelativeToHeight != null) {
            constraints.add(
              '<constraint firstItem="$cid" firstAttribute="top" secondItem="$superId" secondAttribute="bottom" multiplier="${node.topRelativeToHeight}" constant="${node.topOffset}" id="ptr-$cid"/>',
            );
          }
          if (node.bottom != null) {
            final target = node.usesSafeBottom ? 'Bcu-3y-fUS' : superId;
            constraints.add(
              '<constraint firstItem="$target" firstAttribute="bottom" secondItem="$cid" secondAttribute="bottom" constant="${node.bottom}" id="pb-$cid"/>',
            );
          }
        }
        return xml;
      case ColumnNode(:final children):
      case RowNode(:final children):
        final axis = node is RowNode ? 'horizontal' : 'vertical';
        final align = node is RowNode ? 'center' : 'center';
        final id = _nextId();
        final inner = renderChildren(children, superId: id, inStack: true);
        if (fill && !inStack) _pinEdges(id, superId);
        _lastId = id;
        return '<stackView opaque="NO" contentMode="scaleToFill" axis="$axis" alignment="$align" translatesAutoresizingMaskIntoConstraints="NO" id="$id"><subviews>$inner</subviews></stackView>';
      case DecoratedBoxNode(:final color, :final child):
        final id = _nextId();
        final bg = color != null ? _sbColorAttr('backgroundColor', color) : '';
        final inner =
            child != null ? _renderNode(child, superId: id, fill: true) : '';
        if (fill && !inStack) _pinEdges(id, superId);
        _lastId = id;
        return '<view contentMode="scaleToFill" translatesAutoresizingMaskIntoConstraints="NO" id="$id"><subviews>$inner</subviews>$bg</view>';
      case SizedBoxNode(:final width, :final height, :final child):
        final id = _nextId();
        final inner =
            child != null ? _renderNode(child, superId: id, fill: true) : '';
        final cList = <String>[
          if (width != null)
            '<constraint firstAttribute="width" constant="$width" id="sw-$id"/>',
          if (height != null)
            '<constraint firstAttribute="height" constant="$height" id="sh-$id"/>',
        ].join();
        _lastId = id;
        return '<view contentMode="scaleToFill" translatesAutoresizingMaskIntoConstraints="NO" id="$id"><subviews>$inner</subviews><constraints>$cList</constraints></view>';
      case ImageAssetNode(:final assetPath, :final width, :final height):
      case SvgAssetNode(:final assetPath, :final width, :final height):
        final id = _nextId();
        final name = assets.iosNames[assetPath] ?? 'LaunchImage';
        usedImages.add(name);
        final mode = (node is ImageAssetNode && node.fit == 'cover')
            ? 'scaleAspectFill'
            : 'scaleAspectFit';
        final cList = <String>[
          if (width != null)
            '<constraint firstAttribute="width" constant="$width" id="iw-$id"/>',
          if (height != null)
            '<constraint firstAttribute="height" constant="$height" id="ih-$id"/>',
        ].join();
        if (fill && !inStack) _pinEdges(id, superId);
        _lastId = id;
        return '<imageView clipsSubviews="YES" userInteractionEnabled="NO" contentMode="$mode" image="$name" translatesAutoresizingMaskIntoConstraints="NO" id="$id"><constraints>$cList</constraints></imageView>';
      case TextNode(:final text, :final style, :final textAlign):
        final id = _nextId();
        final esc = text
            .replaceAll('&', '&amp;')
            .replaceAll('<', '&lt;')
            .replaceAll('>', '&gt;')
            .replaceAll('"', '&quot;');
        final align = textAlign.contains('center') ? 'center' : 'natural';
        final weight = style.fontWeight >= 700
            ? 'bold'
            : (style.fontWeight >= 600 ? 'semibold' : 'regular');
        final colorXml = _sbColorAttr('textColor', style.color);
        _lastId = id;
        return '<label opaque="NO" userInteractionEnabled="NO" contentMode="left" text="$esc" textAlignment="$align" numberOfLines="0" translatesAutoresizingMaskIntoConstraints="NO" id="$id"><fontDescription key="fontDescription" type="system" weight="$weight" pointSize="${style.fontSize}"/><nil key="highlightedColor"/>$colorXml</label>';
      case ProgressBarNode(:final trackColor, :final height):
        final id = _nextId();
        final bg = _sbColorAttr('backgroundColor', trackColor);
        if (inStack) _pinHorizontal(id, superId);
        _lastId = id;
        return '<view clipsSubviews="YES" contentMode="scaleToFill" translatesAutoresizingMaskIntoConstraints="NO" id="$id"><constraints><constraint firstAttribute="height" constant="$height" id="pbh-$id"/></constraints>$bg</view>';
      case PercentTextNode(:final color, :final fontSize):
        final id = _nextId();
        final colorXml = _sbColorAttr('textColor', color);
        _lastId = id;
        return '<label opaque="NO" userInteractionEnabled="NO" contentMode="left" text="0%" textAlignment="center" translatesAutoresizingMaskIntoConstraints="NO" id="$id"><fontDescription key="fontDescription" type="system" pointSize="$fontSize"/><nil key="highlightedColor"/>$colorXml</label>';
    }
  }

  String? _lastId;

  void _pinEdges(String id, String superId) {
    constraints.addAll([
      '<constraint firstItem="$id" firstAttribute="leading" secondItem="$superId" secondAttribute="leading" id="el-$id"/>',
      '<constraint firstItem="$id" firstAttribute="trailing" secondItem="$superId" secondAttribute="trailing" id="er-$id"/>',
      '<constraint firstItem="$id" firstAttribute="top" secondItem="$superId" secondAttribute="top" id="et-$id"/>',
      '<constraint firstItem="$id" firstAttribute="bottom" secondItem="$superId" secondAttribute="bottom" id="eb-$id"/>',
    ]);
  }

  void _pinHorizontal(String id, String superId) {
    constraints.addAll([
      '<constraint firstItem="$id" firstAttribute="leading" secondItem="$superId" secondAttribute="leading" id="hl-$id"/>',
      '<constraint firstItem="$id" firstAttribute="trailing" secondItem="$superId" secondAttribute="trailing" id="hr-$id"/>',
    ]);
  }
}

extension _ScopeExt<T> on T {
  T also(void Function(T) block) {
    block(this);
    return this;
  }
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
            if (_wantsFullWidth(child)) {
              buf.writeln(
                '    NSLayoutConstraint.activate(['
                '$v.leadingAnchor.constraint(equalTo: $parentVar.leadingAnchor), '
                '$v.trailingAnchor.constraint(equalTo: $parentVar.trailingAnchor)])',
              );
            }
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
          if (parentVar.startsWith('stackView')) {
            if (_stackAxes[parentVar] == '.horizontal') {
              buf.writeln(
                '    NSLayoutConstraint.activate(['
                '$v.topAnchor.constraint(equalTo: $parentVar.topAnchor), '
                '$v.bottomAnchor.constraint(equalTo: $parentVar.bottomAnchor)])',
              );
            } else {
              buf.writeln(
                '    NSLayoutConstraint.activate(['
                '$v.leadingAnchor.constraint(equalTo: $parentVar.leadingAnchor), '
                '$v.trailingAnchor.constraint(equalTo: $parentVar.trailingAnchor)])',
              );
            }
          }
          emitNode(child, parentVar: v, fillParent: child is! CenterNode);
        } else {
          emitNode(child, parentVar: parentVar, fillParent: true);
        }
      case PaddingNode(:final padding, :final child):
        final v = _nextVar('pad');
        buf.writeln('    let $v = UIView()');
        buf.writeln('    $v.translatesAutoresizingMaskIntoConstraints = false');
        _attach(v, parentVar, fillParent: fillParent, isArranged: isArranged);
        if (isArranged && parentVar.startsWith('stackView')) {
          buf.writeln(
            '    NSLayoutConstraint.activate(['
            '$v.leadingAnchor.constraint(equalTo: $parentVar.leadingAnchor), '
            '$v.trailingAnchor.constraint(equalTo: $parentVar.trailingAnchor)])',
          );
        }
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
          emitNode(c, parentVar: v, fillParent: c is! PositionedNode);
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
      case SizedBoxNode(:final width, :final height, :final child):
        final v = _nextVar('sized');
        buf.writeln('    let $v = UIView()');
        buf.writeln('    $v.translatesAutoresizingMaskIntoConstraints = false');
        _attach(v, parentVar, fillParent: fillParent);
        if (width != null && width.isFinite) {
          buf.writeln(
              '    $v.widthAnchor.constraint(equalToConstant: $width).isActive = true');
        }
        if (height != null && height.isFinite) {
          buf.writeln(
              '    $v.heightAnchor.constraint(equalToConstant: $height).isActive = true');
        }
        if (child != null) emitNode(child, parentVar: v, fillParent: true);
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
        final clampedR = math.min(borderRadius, height / 2);
        buf.writeln('    $track.layer.cornerRadius = $clampedR');
        buf.writeln('    $track.clipsToBounds = true');
        _attach(track, parentVar);
        buf.writeln(
            '    $track.heightAnchor.constraint(equalToConstant: $height).isActive = true');
        if (!parentVar.startsWith('pad')) {
          buf.writeln(
              '    $track.leadingAnchor.constraint(equalTo: $parentVar.leadingAnchor).isActive = true');
          buf.writeln(
              '    $track.trailingAnchor.constraint(equalTo: $parentVar.trailingAnchor).isActive = true');
        }
        buf.writeln('    let $fill = UIView()');
        buf.writeln(
            '    $fill.translatesAutoresizingMaskIntoConstraints = false');
        buf.writeln(
            '    $fill.backgroundColor = ${IosIrRenderer._uiColor(fillColor)}');
        buf.writeln('    $fill.layer.cornerRadius = $clampedR');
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

  String? _captureParent;
  String? _capturedDirectChild;

  String? emitNodeAndReturnVar(SplashNode node, {required String parentVar}) {
    final prevParent = _captureParent;
    final prevChild = _capturedDirectChild;
    _captureParent = parentVar;
    _capturedDirectChild = null;
    emitNode(node, parentVar: parentVar);
    final result = _capturedDirectChild;
    _captureParent = prevParent;
    _capturedDirectChild = prevChild;
    return result;
  }

  static bool _wantsFullWidth(SplashNode node) {
    switch (node) {
      case PaddingNode(:final child):
      case ClipRRectNode(:final child):
      case BlurNode(:final child):
      case DecoratedBoxNode(:final child):
      case AlignNode(:final child):
      case CenterNode(:final child):
      case SafeAreaNode(:final child):
        return child != null && _wantsFullWidth(child);
      case SizedBoxNode(:final width, :final child):
        return (width != null && width.isInfinite) ||
            (child != null && _wantsFullWidth(child));
      case ExpandedNode():
      case RowNode():
      case ProgressBarNode():
        return true;
      case ColumnNode(:final children):
        return children.any(_wantsFullWidth);
      default:
        return false;
    }
  }

  final Map<String, String> _stackAxes = {};

  void _emitStackView({
    required String axis,
    required List<SplashNode> children,
    required String parentVar,
    required bool fillParent,
  }) {
    final v = _nextVar('stackView');
    _stackAxes[v] = axis;
    buf.writeln('    let $v = UIStackView()');
    buf.writeln('    $v.translatesAutoresizingMaskIntoConstraints = false');
    buf.writeln('    $v.axis = $axis');
    buf.writeln('    $v.alignment = .center');
    _attach(v, parentVar, fillParent: fillParent);
    for (final c in children) {
      emitNode(c, parentVar: v, isArranged: true);
    }
  }

  void _attach(
    String childVar,
    String parentVar, {
    bool fillParent = false,
    bool isArranged = false,
  }) {
    if (parentVar == _captureParent && _capturedDirectChild == null) {
      _capturedDirectChild = childVar;
    }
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
