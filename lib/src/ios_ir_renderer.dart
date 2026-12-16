// Generated Swift UIKit lines naturally exceed 80 columns.
// ignore_for_file: lines_longer_than_80_chars, cascade_invocations

import 'dart:math' as math;

import 'package:flutter_custom_native_splash/src/asset_copier.dart';
import 'package:flutter_custom_native_splash/src/config.dart';
import 'package:flutter_custom_native_splash/src/splash_ir.dart';
import 'package:flutter_custom_native_splash/src/text_image_renderer.dart';

/// Renders a [SplashScreenIr] tree into Swift `SplashViewController` UIKit code.
abstract final class IosIrRenderer {
  /// Marks the start of the generated splash overlay block in
  /// `AppDelegate.swift`.
  static const overlayBeginMarker =
      '// BEGIN flutter_custom_native_splash (generated, do not edit)';

  /// Marks the end of the generated splash overlay block.
  static const overlayEndMarker = '// END flutter_custom_native_splash';

  /// Builds the marker-wrapped Swift splash overlay block for
  /// `AppDelegate.swift`.
  static String buildSplashOverlaySwift({
    required SplashConfig config,
    required SplashScreenIr ir,
    required AssetMapping assets,
    SplashScreenIr? darkIr,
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
      _SwiftEmitContext(
        assets: assets,
        buf: buf,
        scales: ir.scales,
      ).emitNode(ir.root, parentVar: 'view', isRoot: true);
      if (darkIr != null) {
        final darkBg = _uiColor(darkIr.backgroundColor);
        final darkBuf = StringBuffer();
        _SwiftEmitContext(
          assets: assets,
          buf: darkBuf,
          scales: darkIr.scales,
        ).emitNode(darkIr.root, parentVar: 'view', isRoot: true);
        setupMethods.writeln('  private func setupLightUI() {');
        setupMethods.writeln('    view.backgroundColor = $bg');
        setupMethods.write(buf.toString());
        setupMethods.writeln('  }\n');
        setupMethods.writeln('  private func setupDarkUI() {');
        setupMethods.writeln('    view.backgroundColor = $darkBg');
        setupMethods.write(darkBuf.toString());
        setupMethods.writeln('  }\n');
        setupBody = '''
    if #available(iOS 13.0, *), traitCollection.userInterfaceStyle == .dark {
      setupDarkUI()
    } else {
      setupLightUI()
    }
''';
      } else {
        setupBody = '    view.backgroundColor = $bg\n$buf';
      }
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
        _SwiftEmitContext(
          assets: entry.value.assets,
          buf: fBuf,
          scales: entry.value.ir.scales,
        ).emitNode(entry.value.ir.root, parentVar: 'view', isRoot: true);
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

    final su = ir.screenUtil;
    final scaleDecls = su == null
        ? '''
fileprivate let splashScaleW: CGFloat = 1
fileprivate let splashScaleH: CGFloat = 1
fileprivate let splashScaleM: CGFloat = 1
'''
        : '''
fileprivate let splashScaleW: CGFloat = UIScreen.main.bounds.width / ${su.designWidth}
fileprivate let splashScaleH: CGFloat = UIScreen.main.bounds.height / ${su.designHeight}
fileprivate let splashScaleM: CGFloat = min(splashScaleW, splashScaleH)
''';

    return '''
$overlayBeginMarker
enum SplashOverlay {
  private static var controller: SplashViewController?
  private static var observers: [NSObjectProtocol] = []

  static func install() {
    guard observers.isEmpty, controller == nil else { return }
    let attach: () -> Void = {
      guard controller == nil else { return }
      let windows: [UIWindow]
      if #available(iOS 13.0, *) {
        windows = UIApplication.shared.connectedScenes
          .compactMap { \$0 as? UIWindowScene }
          .flatMap { \$0.windows }
      } else {
        windows = UIApplication.shared.windows
      }
      guard let window = windows.first(where: { \$0.rootViewController is FlutterViewController })
              ?? windows.first(where: { \$0.isKeyWindow }),
            let fvc = window.rootViewController as? FlutterViewController else { return }
      for token in observers {
        NotificationCenter.default.removeObserver(token)
      }
      observers.removeAll()
      fvc.splashScreenView = nil
      if _isDebugAssertConfiguration() {
      if ${config.debugHold == 'storyboard'},
         let sbName = Bundle.main.object(forInfoDictionaryKey: "UILaunchStoryboardName") as? String,
         let sbView = UIStoryboard(name: sbName, bundle: nil).instantiateInitialViewController()?.view {
        for token in observers { NotificationCenter.default.removeObserver(token) }
        observers.removeAll()
        sbView.frame = window.bounds
        sbView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        let marker = UILabel(frame: sbView.bounds)
        marker.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        marker.text = "STORYBOARD"
        marker.textAlignment = .center
        marker.font = UIFont.boldSystemFont(ofSize: 40)
        marker.textColor = .magenta
        sbView.addSubview(marker)
        window.addSubview(sbView)
        DispatchQueue.main.async { window.bringSubviewToFront(sbView) }
        return
      }
      }
      let splash = SplashViewController(flutterViewController: fvc)
      controller = splash
      splash.view.frame = window.bounds
      splash.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
      window.addSubview(splash.view)
      DispatchQueue.main.async {
        window.bringSubviewToFront(splash.view)
      }
    }
    let names: [Notification.Name] = {
      if #available(iOS 13.0, *) {
        return [UIWindow.didBecomeKeyNotification, UIScene.didActivateNotification]
      }
      return [UIWindow.didBecomeKeyNotification]
    }()
    for name in names {
      observers.append(
        NotificationCenter.default.addObserver(
          forName: name,
          object: nil,
          queue: .main
        ) { _ in
          attach()
          DispatchQueue.main.async { attach() }
        }
      )
    }
    DispatchQueue.main.async { attach() }
  }

  fileprivate static func finish() {
    controller = nil
  }
}

class SplashViewController: UIViewController {
  private weak var flutterViewController: FlutterViewController?

  init(flutterViewController: FlutterViewController) {
    self.flutterViewController = flutterViewController
    super.init(nibName: nil, bundle: nil)
  }

  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }

  private var progressTrackView: UIView?
  private var progressFillView: UIView?
  private var progressWidthConstraint: NSLayoutConstraint?
  private var percentLabel: UILabel?

  private var currentProgress: CGFloat = 0
  private let nativeMax: CGFloat = ${config.nativeProgressMax}.0 / 100.0
  private lazy var targetProgress: CGFloat = min(0.85, nativeMax)
  private var lastTickTime: CFTimeInterval = 0
  private var displayLink: CADisplayLink?
  private var lastSentPercent: Int = -1
  private var minDurationElapsed = false
  private var flutterReady = false
  private var hasTransitioned = false
  private var isPreviewFrozen = false
  private let debugHoldNative: Bool = {
    return _isDebugAssertConfiguration() && ${config.debugHold == 'native'}
  }()
  private var channel: FlutterMethodChannel?
  private var lastBlurRect: CGRect = .zero

  private let minDuration: TimeInterval = $minSec
  private let maxTimeout: TimeInterval = $maxSec
  private let progressAnimDuration: TimeInterval = $animSec

  override func viewDidLoad() {
    super.viewDidLoad()
    setupUI()
    if _isDebugAssertConfiguration() {
    if debugHoldNative {
      let marker = UILabel(frame: view.bounds)
      marker.autoresizingMask = [.flexibleWidth, .flexibleHeight]
      marker.text = "NATIVE"
      marker.textAlignment = .center
      marker.font = UIFont.boldSystemFont(ofSize: 40)
      marker.textColor = .magenta
      view.addSubview(marker)
    }
    if let rawObj = UserDefaults.standard.object(forKey: "splashPreviewPercent") {
      let rawInt: Int? = (rawObj as? NSNumber)?.intValue ?? (rawObj as? String).flatMap(Int.init)
      if let raw = rawInt, raw >= 0 {
        isPreviewFrozen = true
        let clamped = min(max(0, min(100, raw)), Int(nativeMax * 100))
        currentProgress = CGFloat(clamped) / 100.0
        targetProgress = currentProgress
        percentLabel?.text = "\\(clamped)%"
        return
      }
    }
    }
    setupChannel()
    flutterViewController?.setFlutterViewDidRenderCallback { [weak self] in
      DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
        self?.flutterReady = true
        self?.tryTransition()
      }
    }
    startProgressTicker()
    DispatchQueue.main.asyncAfter(deadline: .now() + minDuration) { [weak self] in
      self?.minDurationElapsed = true
      self?.tryTransition()
    }
    DispatchQueue.main.asyncAfter(deadline: .now() + maxTimeout) { [weak self] in
      self?.forceTransition()
    }
  }

  override func viewDidLayoutSubviews() {
    super.viewDidLayoutSubviews()
    applyFrostedBlurIfNeeded()
    if isPreviewFrozen, let track = progressTrackView, let widthConstraint = progressWidthConstraint {
      widthConstraint.constant = track.bounds.width * currentProgress
      track.layoutIfNeeded()
    }
  }

  private static var splashFontNames: [String: String] = [:]

  static func splashFont(_ asset: String, size: CGFloat, fallbackWeight: UIFont.Weight) -> UIFont {
    if splashFontNames[asset] == nil {
      if let data = NSDataAsset(name: asset)?.data,
         let provider = CGDataProvider(data: data as CFData),
         let cg = CGFont(provider) {
        CTFontManagerRegisterGraphicsFont(cg, nil)
        splashFontNames[asset] = (cg.postScriptName as String?) ?? ""
      } else {
        splashFontNames[asset] = ""
      }
    }
    if let name = splashFontNames[asset], !name.isEmpty, let f = UIFont(name: name, size: size) {
      return f
    }
    return .systemFont(ofSize: size, weight: fallbackWeight)
  }

  private var frostedBlurSigma: CGFloat = 14.0

  private let blurFadeDuration: TimeInterval = ${config.imageOptimizer.blurFadeMs / 1000.0}

  private func loadFullImage(_ imageView: UIImageView, named name: String) {
    DispatchQueue.global(qos: .userInitiated).async { [weak imageView] in
      guard let full = UIImage(named: name) else { return }
      var decoded = full
      if #available(iOS 15.0, *) {
        decoded = full.preparingForDisplay() ?? full
      }
      DispatchQueue.main.async {
        guard let imageView = imageView else { return }
        if self.blurFadeDuration <= 0 {
          imageView.image = decoded
          return
        }
        UIView.transition(
          with: imageView,
          duration: self.blurFadeDuration,
          options: .transitionCrossDissolve,
          animations: { imageView.image = decoded },
          completion: nil
        )
      }
    }
  }

  private func applyFrostedBlurIfNeeded() {
    guard view.window != nil else { return }
    view.layoutIfNeeded()
    guard view.bounds.size != .zero else { return }
    guard let blurView = view.viewWithTag(9001),
          let bgImgView = blurView.viewWithTag(9002) as? UIImageView else { return }
    let rect = blurView.convert(blurView.bounds, to: view)
    guard rect.width > 1, rect.height > 1, rect != lastBlurRect else { return }
    lastBlurRect = rect

    blurView.isHidden = true
    let s: CGFloat = 0.25
    let fmt = UIGraphicsImageRendererFormat()
    fmt.scale = s
    let snap = UIGraphicsImageRenderer(bounds: view.bounds, format: fmt).image { _ in
      view.drawHierarchy(in: view.bounds, afterScreenUpdates: true)
    }
    blurView.isHidden = false

    guard let cgSnap = snap.cgImage,
          let clamp = CIFilter(name: "CIAffineClamp"),
          let blur = CIFilter(name: "CIGaussianBlur") else { return }
    let cropRect = CGRect(
      x: rect.minX * s,
      y: (view.bounds.height - rect.maxY) * s,
      width: rect.width * s,
      height: rect.height * s
    )
    let ciIn = CIImage(cgImage: cgSnap)
    clamp.setValue(ciIn, forKey: kCIInputImageKey)
    clamp.setValue(NSValue(cgAffineTransform: .identity), forKey: kCIInputTransformKey)
    blur.setValue(clamp.outputImage, forKey: kCIInputImageKey)
    blur.setValue(frostedBlurSigma * s * 0.87, forKey: kCIInputRadiusKey)
    guard let blurred = blur.outputImage else { return }
    let outCi: CIImage
    if let cm = CIFilter(name: "CIColorMatrix") {
      cm.setValue(blurred, forKey: kCIInputImageKey)
      cm.setValue(CIVector(x: 1, y: 0, z: 0, w: 0), forKey: "inputRVector")
      cm.setValue(CIVector(x: 0, y: 1, z: 0, w: 0), forKey: "inputGVector")
      cm.setValue(CIVector(x: 0, y: 0, z: 1, w: 0), forKey: "inputBVector")
      cm.setValue(CIVector(x: 0, y: 0, z: 0, w: 1), forKey: "inputAVector")
      cm.setValue(CIVector(x: -0.016, y: -0.011, z: -0.007, w: 0), forKey: "inputBiasVector")
      outCi = cm.outputImage ?? blurred
    } else {
      outCi = blurred
    }
    let ctx = CIContext(options: nil)
    if let outCg = ctx.createCGImage(outCi, from: cropRect) {
      bgImgView.image = UIImage(cgImage: outCg)
    }
  }

  override func viewDidAppear(_ animated: Bool) {
    super.viewDidAppear(animated)
    applyFrostedBlurIfNeeded()
    if isPreviewFrozen, let track = progressTrackView, let widthConstraint = progressWidthConstraint {
      widthConstraint.constant = track.bounds.width * currentProgress
      track.layoutIfNeeded()
    }
    startProgressTicker()
  }

  private func setupUI() {
$setupBody  }

$setupMethods  private func setupChannel() {
    guard let messenger = flutterViewController?.binaryMessenger else { return }
    channel = FlutterMethodChannel(
      name: "${config.channelName}",
      binaryMessenger: messenger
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
    guard !isPreviewFrozen, displayLink == nil else { return }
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
    if !debugHoldNative && minDurationElapsed && flutterReady && !hasTransitioned
        && currentProgress >= nativeMax - 0.004 {
      completeAndTransition()
    }
  }

  private func completeAndTransition() {
    currentProgress = nativeMax
    percentLabel?.text = "\\(Int(nativeMax * 100))%"
    if let track = progressTrackView, let widthConstraint = progressWidthConstraint {
      widthConstraint.constant = track.bounds.width * nativeMax
    }
    if lastSentPercent != Int(nativeMax * 100) {
      lastSentPercent = Int(nativeMax * 100)
      channel?.invokeMethod("onProgress", arguments: lastSentPercent)
    }
    transitionToFlutter()
  }

  private func updateProgress(_ percent: Int) {
    if isPreviewFrozen { return }
    let clamped = min(nativeMax, CGFloat(max(0, min(100, percent))) / 100.0)
    if clamped > targetProgress {
      targetProgress = clamped
    }
  }

  private func tryTransition() {
    if isPreviewFrozen { return }
    if flutterReady {
      targetProgress = nativeMax
    }
  }

  private func forceTransition() {
    guard !isPreviewFrozen, !hasTransitioned, !debugHoldNative else { return }
    transitionToFlutter()
  }

  private func transitionToFlutter() {
    guard !hasTransitioned else { return }
    hasTransitioned = true
    displayLink?.invalidate()
    displayLink = nil
    channel?.invokeMethod("splashHidden", arguments: nil)
    channel?.setMethodCallHandler(nil)
    view.removeFromSuperview()
    SplashOverlay.finish()
  }

  deinit {
    displayLink?.invalidate()
  }
}
$scaleDecls
$overlayEndMarker
''';
  }

  static String _uiColor(SplashColor c) =>
      'UIColor(red: ${c.red} / 255.0, green: ${c.green} / 255.0, '
      'blue: ${c.blue} / 255.0, alpha: ${c.alphaFraction.toStringAsFixed(3)})';

  /// Asset-catalog name of the stretchable rounded-rect image used by the
  /// Storyboard (Launch screens cannot use runtime `layer.cornerRadius`).
  static double storyboardFontSize(SplashScreenIr ir, TextNode node) {
    final ctx = _StoryboardEmitContext(
      assets: const AssetMapping(
        iosNames: {},
        androidDrawables: {},
        copiedFiles: [],
      ),
      scales: ir.scales,
      screenUtil: ir.screenUtil,
    );
    return double.parse(ctx._v(node, 'fs', node.style.fontSize));
  }

  static String boxImageName(double radius, SplashColor c) =>
      'splash_box_r${radius.round()}_${c.value.toRadixString(16).padLeft(8, '0')}';

  /// Renders [ir] into a static `LaunchScreen.storyboard` XML representing the
  /// exact 0% initial state before Swift `SplashViewController` takes over.
  static String buildLaunchScreenStoryboard({
    required SplashScreenIr ir,
    required AssetMapping assets,
    String? prebakedBgName,
    Map<SplashNode, TextImage> textImages = const {},
  }) {
    const rootId = 'Ze5-6b-2t3';
    final sb = _StoryboardEmitContext(
      assets: assets,
      prebakedBgName: prebakedBgName,
      scales: ir.scales,
      screenUtil: ir.screenUtil,
      textImages: textImages,
      rootId: rootId,
    );
    final rootXml = sb.renderChildren([ir.root], superId: rootId);
    final bgColor = _sbColorAttr('backgroundColor', ir.backgroundColor);
    final resXml = sb.usedImages.map((n) {
      final t = textImages.values.where((v) => v.name == n).firstOrNull;
      if (t != null) {
        return '        <image name="$n" width="${t.width.toStringAsFixed(2)}" height="${t.height.toStringAsFixed(2)}"/>';
      }
      final m = RegExp(r'^splash_box_r(\d+)_').firstMatch(n);
      final d = m == null ? 100 : int.parse(m.group(1)!) * 2 + 1;
      return '        <image name="$n" width="$d" height="$d"/>';
    }).join('\n');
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
  _StoryboardEmitContext({
    required this.assets,
    this.prebakedBgName,
    this.scales = const {},
    this.screenUtil,
    this.textImages = const {},
    this.rootId = '',
  });

  final Map<SplashNode, TextImage> textImages;
  final String rootId;

  static const _refWidth = 393.0;
  static const _refHeight = 852.0;

  final AssetMapping assets;
  final String? prebakedBgName;
  final Map<SplashNode, Map<String, String>> scales;
  final ScreenUtilSpec? screenUtil;

  String _v(SplashNode node, String key, num value) {
    final kind = scales[node]?[key];
    final su = screenUtil;
    if (kind == null || su == null) return '$value';
    final sw = _refWidth / su.designWidth;
    final sh = _refHeight / su.designHeight;
    final f = switch (kind) {
      'w' => sw,
      'h' => sh,
      _ => math.min(sw, sh),
    };
    return (value * f).toStringAsFixed(3);
  }

  String _dim(SplashNode node, String key, num value, String attr, String id,
      String tag,) {
    final kind = scales[node]?[key];
    final su = screenUtil;
    if (kind == null || su == null || value == 0) {
      return '<constraint firstAttribute="$attr" constant="${_v(node, key, value)}" id="$tag-$id"/>';
    }
    final byHeight = kind == 'h';
    final base = byHeight ? su.designHeight : su.designWidth;
    final m = (value / base).toStringAsFixed(6);
    constraints.add(
      '<constraint firstItem="$id" firstAttribute="$attr" secondItem="$rootId" secondAttribute="${byHeight ? 'height' : 'width'}" multiplier="$m" id="$tag-$id"/>',
    );
    return '';
  }

  bool _cardUsed = false;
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
    bool inHorizontalStack = false,
    bool fill = false,
    double clipRadius = 0,
    bool skipBoxBg = false,
    bool safe = false,
  }) {
    switch (node) {
      case SafeAreaNode(:final child):
        if (child == null) return '';
        return _renderNode(child,
            superId: superId,
            inStack: inStack,
            fill: fill,
            clipRadius: clipRadius,
            skipBoxBg: skipBoxBg,
            safe: true,);
      case AlignNode(:final child):
        if (child == null) return '';
        return _renderNode(child,
            superId: superId,
            inStack: inStack,
            fill: fill,
            clipRadius: clipRadius,
            skipBoxBg: skipBoxBg,
            safe: safe,);
      case ClipRRectNode(:final borderRadius, :final child):
        if (child == null) return '';
        return _renderNode(child,
            superId: superId,
            inStack: inStack,
            fill: fill,
            clipRadius: borderRadius > 0 ? borderRadius : clipRadius,
            skipBoxBg: skipBoxBg,
            safe: safe,);
      case BlurNode(:final child):
        if (child == null) return '';
        if (prebakedBgName != null) {
          return _renderNode(child,
              superId: superId,
              inStack: inStack,
              fill: fill,
              clipRadius: clipRadius,
              skipBoxBg: true,);
        }
        final id = _nextId();
        final cvId = _nextId();
        final inner = _renderNode(child, superId: cvId, fill: true);
        if (fill && !inStack) _pinEdges(id, superId);
        if (inStack) _pinHorizontal(id, superId);
        _lastId = id;
        return '<visualEffectView opaque="NO" clipsSubviews="YES" contentMode="scaleToFill" translatesAutoresizingMaskIntoConstraints="NO" id="$id"><view key="contentView" opaque="NO" clipsSubviews="YES" multipleTouchEnabled="YES" contentMode="center" insetsLayoutMarginsFromSafeArea="NO" id="$cvId"><subviews>$inner</subviews></view><blurEffect style="systemUltraThinMaterialLight"/></visualEffectView>';
      case ExpandedNode(:final child):
        if (child == null) return '';
        if (inStack) {
          final id = _nextId();
          final inner =
              _renderNode(child, superId: id, fill: child is! CenterNode);
          if (!inHorizontalStack) {
            _pinHorizontal(id, superId);
          }
          _lastId = id;
          return '<view contentMode="scaleToFill" verticalHuggingPriority="249" horizontalHuggingPriority="249" horizontalCompressionResistancePriority="250" translatesAutoresizingMaskIntoConstraints="NO" id="$id"><subviews>$inner</subviews></view>';
        }
        return _renderNode(child, superId: superId, fill: true);
      case CenterNode(:final child):
        if (child == null) return '';
        final xml = _renderNode(child, superId: superId);
        final cid = _lastId;
        if (cid != null) {
          constraints.addAll([
            '<constraint firstItem="$cid" firstAttribute="centerX" secondItem="$superId" secondAttribute="centerX" id="cx-$cid"/>',
            '<constraint firstItem="$cid" firstAttribute="centerY" secondItem="$superId" secondAttribute="centerY" id="cy-$cid"/>',
          ]);
          if (_SwiftEmitContext._wantsFullWidth(child)) {
            _pinHorizontal(cid, superId);
          }
        }
        return xml;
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
    <constraint firstItem="${_lastId ?? id}" firstAttribute="leading" secondItem="$id" secondAttribute="leading" constant="${_v(node, 'pl', padding.left)}" id="c-l-$id"/>
    <constraint firstItem="$id" firstAttribute="trailing" secondItem="${_lastId ?? id}" secondAttribute="trailing" constant="${_v(node, 'pr', padding.right)}" id="c-r-$id"/>
    <constraint firstItem="${_lastId ?? id}" firstAttribute="top" secondItem="$id" secondAttribute="top" constant="${_v(node, 'pt', padding.top)}" id="c-t-$id"/>
    <constraint firstItem="$id" firstAttribute="bottom" secondItem="${_lastId ?? id}" secondAttribute="bottom" constant="${_v(node, 'pb', padding.bottom)}" id="c-b-$id"/>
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
              '<constraint firstItem="$cid" firstAttribute="leading" secondItem="$superId" secondAttribute="leading" constant="${_v(node, 'ml', node.left!)}" id="pl-$cid"/>',
            );
          }
          if (node.right != null) {
            constraints.add(
              '<constraint firstItem="$superId" firstAttribute="trailing" secondItem="$cid" secondAttribute="trailing" constant="${_v(node, 'mr', node.right!)}" id="pr-$cid"/>',
            );
          }
          if (node.top != null) {
            final target = node.usesSafeTop ? 'Bcu-3y-fUS' : superId;
            constraints.add(
              '<constraint firstItem="$cid" firstAttribute="top" secondItem="$target" secondAttribute="top" constant="${_v(node, 'mt', node.top!)}" id="pt-$cid"/>',
            );
          } else if (node.topRelativeToHeight != null) {
            constraints.add(
              '<constraint firstItem="$cid" firstAttribute="top" secondItem="$superId" secondAttribute="bottom" multiplier="${node.topRelativeToHeight}" constant="${_v(node, 'to', node.topOffset)}" id="ptr-$cid"/>',
            );
          }
          if (node.bottom != null) {
            final target = node.usesSafeBottom ? 'Bcu-3y-fUS' : superId;
            constraints.add(
              '<constraint firstItem="$target" firstAttribute="bottom" secondItem="$cid" secondAttribute="bottom" constant="${_v(node, 'mb', node.bottom!)}" id="pb-$cid"/>',
            );
          }
        }
        return xml;
      case ColumnNode(:final children):
      case RowNode(:final children):
        final isRow = node is RowNode;
        final axis = isRow ? 'horizontal' : 'vertical';
        const align = 'center';
        final id = _nextId();
        final inner = children
            .map((c) => _renderNode(
                  c,
                  superId: id,
                  inStack: true,
                  inHorizontalStack: isRow,
                ),)
            .where((s) => s.isNotEmpty)
            .join('\n');
        if (fill && !inStack) _pinEdges(id, superId, safe: safe);
        _lastId = id;
        return '<stackView opaque="NO" contentMode="scaleToFill" axis="$axis" alignment="$align" translatesAutoresizingMaskIntoConstraints="NO" id="$id"><subviews>$inner</subviews></stackView>';
      case DecoratedBoxNode(:final color, :final borderRadius, :final child):
        final id = _nextId();
        final cardImg = (skipBoxBg && prebakedBgName != null && !_cardUsed)
            ? '${prebakedBgName}_card'
            : null;
        if (cardImg != null) _cardUsed = true;
        final roundedImg = cardImg ??
            ((!skipBoxBg && color != null && borderRadius > 0)
                ? IosIrRenderer.boxImageName(borderRadius, color)
                : null);
        final bg = (!skipBoxBg && color != null && roundedImg == null)
            ? _sbColorAttr('backgroundColor', color)
            : '';
        var bgImgXml = '';
        if (roundedImg != null) {
          usedImages.add(roundedImg);
          final bgId = _nextId();
          bgImgXml =
              '<imageView clipsSubviews="YES" userInteractionEnabled="NO" contentMode="scaleToFill" image="$roundedImg" translatesAutoresizingMaskIntoConstraints="NO" id="$bgId"/>';
          _pinEdges(bgId, id);
        }
        final inner =
            child != null ? _renderNode(child, superId: id, fill: true) : '';
        if (fill && !inStack) _pinEdges(id, superId, safe: safe);
        if (inStack) _pinHorizontal(id, superId);
        _lastId = id;
        return '<view contentMode="scaleToFill" translatesAutoresizingMaskIntoConstraints="NO" id="$id"><subviews>$bgImgXml$inner</subviews>$bg</view>';
      case SizedBoxNode(:final width, :final height, :final child):
        final id = _nextId();
        final inner =
            child != null ? _renderNode(child, superId: id, fill: true) : '';
        final cList = <String>[
          if (width != null && width.isFinite)
            _dim(node, 'w', width, 'width', id, 'sw'),
          if (height != null && height.isFinite)
            _dim(node, 'h', height, 'height', id, 'sh'),
        ].join();
        if (fill && !inStack) _pinEdges(id, superId);
        _lastId = id;
        return '<view contentMode="scaleToFill" translatesAutoresizingMaskIntoConstraints="NO" id="$id"><subviews>$inner</subviews><constraints>$cList</constraints></view>';
      case ImageAssetNode(:final assetPath, :final width, :final height):
      case SvgAssetNode(:final assetPath, :final width, :final height):
        final id = _nextId();
        final isCoverBg = node is ImageAssetNode && node.fit == 'cover';
        final name = (isCoverBg && prebakedBgName != null)
            ? prebakedBgName!
            : (assets.iosNames[assetPath] ?? 'LaunchImage');
        usedImages.add(name);
        final mode = (node is ImageAssetNode && node.fit == 'cover')
            ? 'scaleAspectFill'
            : 'scaleAspectFit';
        final effW = width ?? (node is SvgAssetNode ? 24.0 : null);
        final effH = height ?? (node is SvgAssetNode ? 24.0 : null);
        final cList = <String>[
          if (effW != null)
            _dim(node, 'w', effW, 'width', id, 'iw'),
          if (effH != null)
            _dim(node, 'h', effH, 'height', id, 'ih'),
        ].join();
        if (fill && !inStack) _pinEdges(id, superId);
        final hugAttr = inStack
            ? ' horizontalHuggingPriority="252" horizontalCompressionResistancePriority="752"'
            : '';
        _lastId = id;
        return '<imageView clipsSubviews="YES" userInteractionEnabled="NO" contentMode="$mode"$hugAttr image="$name" translatesAutoresizingMaskIntoConstraints="NO" id="$id"><constraints>$cList</constraints></imageView>';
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
            : (style.fontWeight >= 600
                ? 'semibold'
                : (style.fontWeight >= 500 ? 'medium' : 'regular'));
        final colorXml = _sbColorAttr('textColor', style.color);
        if (fill && !inStack) _pinEdges(id, superId);
        _lastId = id;
        final textImg = textImages[node];
        if (textImg != null) {
          usedImages.add(textImg.name);
          constraints.addAll([
            if (scales[node]?['fs'] == null)
              '<constraint firstItem="$id" firstAttribute="width" constant="${textImg.width.toStringAsFixed(3)}" id="tw-$id"/>'
            else
              '<constraint firstItem="$id" firstAttribute="width" secondItem="$rootId" secondAttribute="width" multiplier="${(textImg.width / _refWidth).toStringAsFixed(6)}" id="tw-$id"/>',
            '<constraint firstItem="$id" firstAttribute="height" secondItem="$id" secondAttribute="width" multiplier="${(textImg.height / textImg.width).toStringAsFixed(6)}" id="th-$id"/>',
          ]);
          const cl = '';
          return '<imageView clipsSubviews="YES" userInteractionEnabled="NO" contentMode="scaleToFill" image="${textImg.name}" translatesAutoresizingMaskIntoConstraints="NO" id="$id">$cl</imageView>';
        }
        final fsBase = double.parse(_v(node, 'fs', style.fontSize));
        final fs = ((style.letterSpacing ?? 0) != 0 ? fsBase * 1.04 : fsBase)
            .toStringAsFixed(3);
        return '<label opaque="NO" userInteractionEnabled="NO" contentMode="left" text="$esc" textAlignment="$align" numberOfLines="0" translatesAutoresizingMaskIntoConstraints="NO" id="$id"><fontDescription key="fontDescription" type="system" weight="$weight" pointSize="$fs"/><nil key="highlightedColor"/>$colorXml</label>';
      case ProgressBarNode(:final trackColor, :final height):
        final id = _nextId();
        final bg = _sbColorAttr('backgroundColor', trackColor);
        if (inStack) _pinHorizontal(id, superId);
        _lastId = id;
        return '<view clipsSubviews="YES" contentMode="scaleToFill" translatesAutoresizingMaskIntoConstraints="NO" id="$id"><constraints><constraint firstAttribute="height" constant="${_v(node, 'h', height)}" id="pbh-$id"/></constraints>$bg</view>';
      case PercentTextNode(:final color, :final fontSize):
        final id = _nextId();
        final colorXml = _sbColorAttr('textColor', color);
        _lastId = id;
        return '<label opaque="NO" userInteractionEnabled="NO" contentMode="left" text="0%" textAlignment="center" translatesAutoresizingMaskIntoConstraints="NO" id="$id"><fontDescription key="fontDescription" type="system" pointSize="${_v(node, 'fs', fontSize)}"/><nil key="highlightedColor"/>$colorXml</label>';
    }
  }

  String? _lastId;

  void _pinEdges(String id, String superId, {bool safe = false}) {
    final t = safe ? 'Bcu-3y-fUS' : superId;
    constraints.addAll([
      '<constraint firstItem="$id" firstAttribute="leading" secondItem="$t" secondAttribute="leading" id="el-$id"/>',
      '<constraint firstItem="$id" firstAttribute="trailing" secondItem="$t" secondAttribute="trailing" id="er-$id"/>',
      '<constraint firstItem="$id" firstAttribute="top" secondItem="$t" secondAttribute="top" id="et-$id"/>',
      '<constraint firstItem="$id" firstAttribute="bottom" secondItem="$t" secondAttribute="bottom" id="eb-$id"/>',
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
  _SwiftEmitContext({
    required this.assets,
    required this.buf,
    this.scales = const {},
  });

  final AssetMapping assets;
  final StringBuffer buf;
  final Map<SplashNode, Map<String, String>> scales;

  String _n(SplashNode node, String key, num value) {
    final kind = scales[node]?[key];
    if (kind == null) return '$value';
    final f = switch (kind) {
      'w' => 'splashScaleW',
      'h' => 'splashScaleH',
      _ => 'splashScaleM',
    };
    return '($value * $f)';
  }

  int _counter = 0;
  bool _pendingSafe = false;

  String _nextVar(String prefix) => '$prefix${_counter++}';

  void emitNode(
    SplashNode node, {
    required String parentVar,
    bool isRoot = false,
    bool fillParent = false,
    bool isArranged = false,
    bool skipBoxBg = false,
  }) {
    switch (node) {
      case SafeAreaNode(:final child):
        if (child != null) {
          _pendingSafe = true;
          emitNode(child,
              parentVar: parentVar, isRoot: isRoot, fillParent: true,);
          _pendingSafe = false;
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
              '    $v.translatesAutoresizingMaskIntoConstraints = false',);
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
                '    $v.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)',
              );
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
              '$cv.leadingAnchor.constraint(equalTo: $v.leadingAnchor, constant: ${_n(node, 'pl', padding.left)}), '
              '$cv.trailingAnchor.constraint(equalTo: $v.trailingAnchor, constant: -${_n(node, 'pr', padding.right)}), '
              '$cv.topAnchor.constraint(equalTo: $v.topAnchor, constant: ${_n(node, 'pt', padding.top)}), '
              '$cv.bottomAnchor.constraint(equalTo: $v.bottomAnchor, constant: -${_n(node, 'pb', padding.bottom)})])',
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
              '$v.leadingAnchor.constraint(equalTo: $parentVar.leadingAnchor, constant: ${_n(node, 'ml', node.left!)})',
            );
          }
          if (node.right != null) {
            constraints.add(
              '$v.trailingAnchor.constraint(equalTo: $parentVar.trailingAnchor, constant: -${_n(node, 'mr', node.right!)})',
            );
          }
          if (node.top != null) {
            final anchor = node.usesSafeTop
                ? '$parentVar.safeAreaLayoutGuide.topAnchor'
                : '$parentVar.topAnchor';
            constraints.add(
              '$v.topAnchor.constraint(equalTo: $anchor, constant: ${_n(node, 'mt', node.top!)})',
            );
          } else if (node.topRelativeToHeight != null) {
            constraints.add(
              'NSLayoutConstraint(item: $v, attribute: .top, relatedBy: .equal, '
              'toItem: $parentVar, attribute: .bottom, '
              'multiplier: ${node.topRelativeToHeight}, constant: ${_n(node, 'to', node.topOffset)})',
            );
          }
          if (node.bottom != null) {
            final anchor = node.usesSafeBottom
                ? '$parentVar.safeAreaLayoutGuide.bottomAnchor'
                : '$parentVar.bottomAnchor';
            constraints.add(
              '$v.bottomAnchor.constraint(equalTo: $anchor, constant: -${_n(node, 'mb', node.bottom!)})',
            );
          }
          if (constraints.isNotEmpty) {
            buf.writeln(
                '    NSLayoutConstraint.activate([${constraints.join(', ')}])',);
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
        buf.writeln(
            '    $v.layer.cornerRadius = ${_n(node, 'cr', borderRadius)}',);
        buf.writeln('    $v.clipsToBounds = true');
        _attach(v, parentVar, fillParent: fillParent);
        if (child != null) emitNode(child, parentVar: v, fillParent: true);
      case BlurNode(:final child, :final sigmaX):
        buf.writeln('    self.frostedBlurSigma = $sigmaX');
        final v = _nextVar('blur');
        final vBg = '${v}Bg';
        buf.writeln('    let $v = UIView()');
        buf.writeln('    $v.translatesAutoresizingMaskIntoConstraints = false');
        buf.writeln('    $v.clipsToBounds = true');
        buf.writeln('    $v.tag = 9001');
        _attach(v, parentVar, fillParent: true);
        buf.writeln('    let $vBg = UIImageView()');
        buf.writeln(
            '    $vBg.translatesAutoresizingMaskIntoConstraints = false',);
        buf.writeln('    $vBg.contentMode = .scaleToFill');
        buf.writeln('    $vBg.tag = 9002');
        buf.writeln('    $v.addSubview($vBg)');
        buf.writeln(
          '    NSLayoutConstraint.activate(['
          '$vBg.leadingAnchor.constraint(equalTo: $v.leadingAnchor), '
          '$vBg.trailingAnchor.constraint(equalTo: $v.trailingAnchor), '
          '$vBg.topAnchor.constraint(equalTo: $v.topAnchor), '
          '$vBg.bottomAnchor.constraint(equalTo: $v.bottomAnchor)])',
        );
        if (child != null) {
          emitNode(child, parentVar: v, fillParent: true);
        }
      case DecoratedBoxNode(
          :final color,
          :final borderRadius,
          :final borderColor,
          :final borderWidth,
          :final child,
        ):
        final v = _nextVar('box');
        buf.writeln('    let $v = UIView()');
        buf.writeln('    $v.translatesAutoresizingMaskIntoConstraints = false');
        if (!skipBoxBg && color != null) {
          buf.writeln(
              '    $v.backgroundColor = ${IosIrRenderer._uiColor(color)}',);
        }
        if (borderRadius > 0) {
          buf.writeln(
              '    $v.layer.cornerRadius = ${_n(node, 'cr', borderRadius)}',);
          buf.writeln('    $v.clipsToBounds = true');
        }
        if (borderColor != null && borderWidth > 0) {
          buf.writeln('    $v.layer.borderWidth = $borderWidth');
          buf.writeln(
            '    $v.layer.borderColor = '
            '${IosIrRenderer._uiColor(borderColor)}.cgColor',
          );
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
              '    $v.widthAnchor.constraint(equalToConstant: ${_n(node, 'w', width)}).isActive = true',);
        }
        if (height != null && height.isFinite) {
          buf.writeln(
              '    $v.heightAnchor.constraint(equalToConstant: ${_n(node, 'h', height)}).isActive = true',);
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
        final blurName = name == assets.iosNames[assetPath]
            ? assets.iosBlurNames[assetPath]
            : null;
        buf.writeln(
          '    let $v = UIImageView(image: UIImage(named: "${blurName ?? name}"))',
        );
        buf.writeln('    $v.translatesAutoresizingMaskIntoConstraints = false');
        buf.writeln('    $v.contentMode = $mode');
        buf.writeln('    $v.clipsToBounds = true');
        if (blurName != null) {
          buf.writeln('    loadFullImage($v, named: "$name")');
        }
        _attach(v, parentVar, fillParent: fillParent);
        if (width != null) {
          buf.writeln(
              '    $v.widthAnchor.constraint(equalToConstant: ${_n(node, 'w', width)}).isActive = true',);
        }
        if (height != null) {
          buf.writeln(
              '    $v.heightAnchor.constraint(equalToConstant: ${_n(node, 'h', height)}).isActive = true',);
        }
      case SvgAssetNode(:final assetPath, :final width, :final height):
        final v = _nextVar('svg');
        final name = assets.iosNames[assetPath] ?? 'LaunchImage';
        buf.writeln('    let $v = UIImageView(image: UIImage(named: "$name"))');
        buf.writeln('    $v.translatesAutoresizingMaskIntoConstraints = false');
        buf.writeln('    $v.contentMode = .scaleAspectFit');
        _attach(v, parentVar);
        buf.writeln(
            '    $v.widthAnchor.constraint(equalToConstant: ${_n(node, 'w', width ?? 24)}).isActive = true',);
        buf.writeln(
            '    $v.heightAnchor.constraint(equalToConstant: ${_n(node, 'h', height ?? 24)}).isActive = true',);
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
            '    $v.textColor = ${IosIrRenderer._uiColor(style.color)}',);
        final fontAsset =
            assets.iosFonts['${style.fontFamily}|${style.fontWeight}'];
        buf.writeln(fontAsset != null
            ? '    $v.font = SplashViewController.splashFont("$fontAsset", size: ${_n(node, 'fs', style.fontSize)}, fallbackWeight: $weight)'
            : '    $v.font = .systemFont(ofSize: ${_n(node, 'fs', style.fontSize)}, weight: $weight)',);
        final lineHeight = style.height;
        final hasLh = lineHeight != null && lineHeight > 0;
        final ls = style.letterSpacing ?? 0;
        if (hasLh || fontAsset == null || ls != 0) {
          final lh = hasLh
              ? '(${_n(node, 'fs', style.fontSize)} * $lineHeight)'
              : '0.0';
          buf.writeln('    do {');
          buf.writeln('      let ps = NSMutableParagraphStyle()');
          if (hasLh) {
            buf.writeln('      ps.minimumLineHeight = $lh');
            buf.writeln('      ps.maximumLineHeight = $lh');
          }
          buf.writeln('      ps.alignment = $align');
          final baseline =
              hasLh ? ', .baselineOffset: ($lh - $v.font.lineHeight) / 4' : '';
          buf.writeln(
              '      $v.attributedText = NSAttributedString(string: "$escaped", attributes: [.font: $v.font as Any, .foregroundColor: $v.textColor as Any, .paragraphStyle: ps, .kern: $ls$baseline])',);
          buf.writeln('    }');
        }
        buf.writeln(
            '    $v.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)',);
        _attach(v, parentVar, fillParent: fillParent);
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
            '    $track.translatesAutoresizingMaskIntoConstraints = false',);
        buf.writeln(
            '    $track.backgroundColor = ${IosIrRenderer._uiColor(trackColor)}',);
        final clampedR = math.min(borderRadius, height / 2);
        final hExpr = _n(node, 'h', height);
        final rExpr = _n(node, 'cr', clampedR);
        buf.writeln('    $track.layer.cornerRadius = $rExpr');
        buf.writeln('    $track.clipsToBounds = true');
        _attach(track, parentVar);
        buf.writeln(
            '    $track.heightAnchor.constraint(equalToConstant: $hExpr).isActive = true',);
        if (!parentVar.startsWith('pad')) {
          buf.writeln(
              '    $track.leadingAnchor.constraint(equalTo: $parentVar.leadingAnchor).isActive = true',);
          buf.writeln(
              '    $track.trailingAnchor.constraint(equalTo: $parentVar.trailingAnchor).isActive = true',);
        }
        buf.writeln('    let $fill = UIView()');
        buf.writeln(
            '    $fill.translatesAutoresizingMaskIntoConstraints = false',);
        buf.writeln(
            '    $fill.backgroundColor = ${IosIrRenderer._uiColor(fillColor)}',);
        buf.writeln('    $fill.layer.cornerRadius = $rExpr');
        buf.writeln('    $track.addSubview($fill)');
        buf.writeln(
            '    let wConstraint = $fill.widthAnchor.constraint(equalToConstant: 0)',);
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
            '    $v.font = .monospacedDigitSystemFont(ofSize: ${_n(node, 'fs', fontSize)}, weight: .medium)',);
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
    final useSafe = _pendingSafe;
    _pendingSafe = false;
    if (fillParent && !isArranged && !parentVar.startsWith('stackView')) {
      final g = useSafe ? '$parentVar.safeAreaLayoutGuide' : parentVar;
      buf.writeln(
        '    NSLayoutConstraint.activate(['
        '$childVar.leadingAnchor.constraint(equalTo: $g.leadingAnchor), '
        '$childVar.trailingAnchor.constraint(equalTo: $g.trailingAnchor), '
        '$childVar.topAnchor.constraint(equalTo: $g.topAnchor), '
        '$childVar.bottomAnchor.constraint(equalTo: $g.bottomAnchor)])',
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
