import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_custom_native_splash/src/asset_copier.dart';
import 'package:flutter_custom_native_splash/src/config.dart';
import 'package:flutter_custom_native_splash/src/image_optimizer.dart';
import 'package:flutter_custom_native_splash/src/ios_ir_renderer.dart';
import 'package:flutter_custom_native_splash/src/splash_ir.dart';
import 'package:flutter_custom_native_splash/src/text_image_renderer.dart';
import 'package:image/image.dart' as img;

/// Generates iOS native splash files (`LaunchScreen.storyboard`,
/// `AppDelegate.swift`, and `Info.plist` scene manifest).
abstract final class IosSplashGenerator {
  static List<String> generate({
    required String projectRoot,
    required SplashConfig config,
  }) {
    final iosDir = Directory('$projectRoot/ios/Runner');
    if (!iosDir.existsSync()) {
      throw StateError('iOS Runner directory not found at ${iosDir.path}');
    }

    final written = <String>[];
    final imageName = _resolveIosImageName(
      iosDir.path,
      config.iosLaunchImageName,
    );

    final storyboardFile =
        File('${iosDir.path}/Base.lproj/LaunchScreen.storyboard')
          ..parent.createSync(recursive: true)
          ..writeAsStringSync(
            buildLaunchScreenStoryboard(config, imageName: imageName),
          );
    written.add(storyboardFile.path);

    final appDelegateFile = File('${iosDir.path}/AppDelegate.swift')
      ..writeAsStringSync(
        buildAppDelegateSwift(config, imageName: imageName),
      );
    written.add(appDelegateFile.path);

    final infoPlistFile = File('${iosDir.path}/Info.plist');
    if (infoPlistFile.existsSync()) {
      final updated = updateInfoPlist(infoPlistFile.readAsStringSync());
      infoPlistFile.writeAsStringSync(updated);
      written.add(infoPlistFile.path);
    }

    final catalog = Directory('${iosDir.path}/Assets.xcassets');
    if (catalog.existsSync()) {
      TextImageRenderer.tagSrgb(
        catalog
            .listSync(recursive: true)
            .whereType<File>()
            .where(
              (f) =>
                  f.path.contains('/splash_') &&
                  (f.path.endsWith('.png') || f.path.endsWith('.jpg')),
            )
            .map((f) => f.path),
      );
    }

    return written;
  }

  static String _resolveIosImageName(String iosDirPath, String requested) {
    if (requested != 'LaunchImage') return requested;

    final launchSet = Directory(
      '$iosDirPath/Assets.xcassets/LaunchImage.imageset',
    );
    if (launchSet.existsSync()) {
      final hasRealImage = launchSet.listSync().any(
            (e) => e is File && e.path.endsWith('.png') && e.lengthSync() > 512,
          );
      if (hasRealImage) return requested;
    }

    final appIconDir = Directory(
      '$iosDirPath/Assets.xcassets/AppIcon.appiconset',
    );
    if (!appIconDir.existsSync()) return requested;

    final icon1024 = File('${appIconDir.path}/Icon-App-1024x1024@1x.png');
    final icon3x = File('${appIconDir.path}/Icon-App-60x60@3x.png');
    final src = icon1024.existsSync() ? icon1024 : icon3x;
    if (!src.existsSync()) return requested;

    if (launchSet.existsSync()) {
      for (final entity in launchSet.listSync()) {
        if (entity is File && entity.path.endsWith('.png')) {
          entity.deleteSync();
        }
      }
    }
    launchSet.createSync(recursive: true);
    src.copySync('${launchSet.path}/LaunchImage.png');
    File('${launchSet.path}/Contents.json').writeAsStringSync('''
{
  "images" : [
    {
      "filename" : "LaunchImage.png",
      "idiom" : "universal",
      "scale" : "3x"
    }
  ],
  "info" : {
    "author" : "xcode",
    "version" : 1
  }
}
''');
    return 'LaunchImage';
  }

  static String buildLaunchScreenStoryboard(
    SplashConfig config, {
    String? imageName,
  }) {
    final bg = SplashConfig.parseHexRgb(
      config.effectiveIosLaunchScreenBackgroundHex,
    );
    final r = (bg.r / 255.0).toStringAsFixed(6);
    final g = (bg.g / 255.0).toStringAsFixed(6);
    final b = (bg.b / 255.0).toStringAsFixed(6);
    final track = SplashConfig.parseHexRgb(config.progressTrackColorHex);
    final tr = (track.r / 255.0).toStringAsFixed(6);
    final tg = (track.g / 255.0).toStringAsFixed(6);
    final tb = (track.b / 255.0).toStringAsFixed(6);
    final text = SplashConfig.parseHexRgb(config.percentTextColorHex);
    final lr = (text.r / 255.0).toStringAsFixed(6);
    final lg = (text.g / 255.0).toStringAsFixed(6);
    final lb = (text.b / 255.0).toStringAsFixed(6);

    final barPad = config.progressHorizontalPadding;
    final barBottom = config.progressBottomMargin;
    final image = imageName ?? config.iosLaunchImageName;

    final percentSubview = config.showPercentText
        ? '''
                            <label opaque="NO" userInteractionEnabled="NO" contentMode="left" horizontalHuggingPriority="251" verticalHuggingPriority="251" text="0%" textAlignment="center" lineBreakMode="tailTruncation" baselineAdjustment="alignBaselines" adjustsFontSizeToFit="NO" translatesAutoresizingMaskIntoConstraints="NO" id="LBL-00-Pct">
                                <rect key="frame" x="187" y="751.5" width="19" height="14.5"/>
                                <fontDescription key="fontDescription" type="system" pointSize="12"/>
                                <color key="textColor" red="$lr" green="$lg" blue="$lb" alpha="1" colorSpace="custom" customColorSpace="sRGB"/>
                                <nil key="highlightedColor"/>
                            </label>
'''
        : '';

    final trackSubview = config.showProgressBar
        ? '''
                            <view contentMode="scaleToFill" translatesAutoresizingMaskIntoConstraints="NO" id="TRK-00-Bar">
                                <rect key="frame" x="$barPad" y="774" width="297" height="4"/>
                                <color key="backgroundColor" red="$tr" green="$tg" blue="$tb" alpha="1" colorSpace="custom" customColorSpace="sRGB"/>
                                <constraints>
                                    <constraint firstAttribute="height" constant="4" id="HGT-00-Bar"/>
                                </constraints>
                            </view>
'''
        : '';

    final trackConstraints = config.showProgressBar
        ? '''
                            <constraint firstItem="TRK-00-Bar" firstAttribute="leading" secondItem="Ze5-6b-2t3" secondAttribute="leading" constant="$barPad" id="LDG-00-Bar"/>
                            <constraint firstItem="TRK-00-Bar" firstAttribute="trailing" secondItem="Ze5-6b-2t3" secondAttribute="trailing" constant="-$barPad" id="TRL-00-Bar"/>
                            <constraint firstItem="Bcu-3y-fUS" firstAttribute="bottom" secondItem="TRK-00-Bar" secondAttribute="bottom" constant="$barBottom" id="BTM-00-Bar"/>
'''
        : '';

    final percentConstraints = config.showPercentText
        ? (config.showProgressBar
            ? '''
                            <constraint firstItem="LBL-00-Pct" firstAttribute="centerX" secondItem="Ze5-6b-2t3" secondAttribute="centerX" id="CX-00-Pct"/>
                            <constraint firstItem="TRK-00-Bar" firstAttribute="top" secondItem="LBL-00-Pct" secondAttribute="bottom" constant="8" id="TOP-00-Pct"/>
'''
            : '''
                            <constraint firstItem="LBL-00-Pct" firstAttribute="centerX" secondItem="Ze5-6b-2t3" secondAttribute="centerX" id="CX-00-Pct"/>
                            <constraint firstItem="Bcu-3y-fUS" firstAttribute="bottom" secondItem="LBL-00-Pct" secondAttribute="bottom" constant="$barBottom" id="BTM-00-Pct"/>
''')
        : '';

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
                    <view key="view" contentMode="scaleToFill" id="Ze5-6b-2t3">
                        <rect key="frame" x="0.0" y="0.0" width="393" height="852"/>
                        <autoresizingMask key="autoresizingMask" widthSizable="YES" heightSizable="YES"/>
                        <subviews>
                            <imageView clipsSubviews="YES" userInteractionEnabled="NO" contentMode="scaleAspectFit" horizontalHuggingPriority="251" verticalHuggingPriority="251" image="$image" translatesAutoresizingMaskIntoConstraints="NO" id="YRO-k0-Ey4">
                                <rect key="frame" x="136.5" y="366" width="120" height="120"/>
                                <constraints>
                                    <constraint firstAttribute="width" constant="120" id="WDT-00-Img"/>
                                    <constraint firstAttribute="height" constant="120" id="HGT-00-Img"/>
                                </constraints>
                            </imageView>
$percentSubview$trackSubview                        </subviews>
                        <viewLayoutGuide key="safeArea" id="Bcu-3y-fUS"/>
                        <color key="backgroundColor" red="$r" green="$g" blue="$b" alpha="1" colorSpace="custom" customColorSpace="sRGB"/>
                        <constraints>
                            <constraint firstItem="YRO-k0-Ey4" firstAttribute="centerX" secondItem="Ze5-6b-2t3" secondAttribute="centerX" id="centerX-YRO"/>
                            <constraint firstItem="YRO-k0-Ey4" firstAttribute="centerY" secondItem="Ze5-6b-2t3" secondAttribute="centerY" id="centerY-YRO"/>
$trackConstraints$percentConstraints                        </constraints>
                    </view>
                </viewController>
                <placeholder placeholderIdentifier="IBFirstResponder" id="iYj-Kq-Ea1" userLabel="First Responder" sceneMemberID="firstResponder"/>
            </objects>
            <point key="canvasLocation" x="53" y="375"/>
        </scene>
    </scenes>
    <resources>
        <image name="$image" width="333.33334350585938" height="333.33334350585938"/>
    </resources>
</document>
''';
  }

  static String buildAppDelegateSwift(
    SplashConfig config, {
    String? imageName,
  }) {
    final image = imageName ?? config.iosLaunchImageName;
    final bg = _uiColorLiteral(config.backgroundColorHex);
    final track = _uiColorLiteral(config.progressTrackColorHex);
    final fill = _uiColorLiteral(config.progressFillColorHex);
    final text = _uiColorLiteral(config.percentTextColorHex);
    final minSec = (config.minDurationMs / 1000.0).toStringAsFixed(3);
    final maxSec = (config.maxTimeoutMs / 1000.0).toStringAsFixed(3);
    final animSec = (config.progressAnimMs / 1000.0).toStringAsFixed(3);
    final showBar = config.showProgressBar ? 'true' : 'false';
    final showPercent = config.showPercentText ? 'true' : 'false';

    return '''
import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}

@objc class SceneDelegate: UIResponder, UIWindowSceneDelegate {
  var window: UIWindow?

  func scene(
    _ scene: UIScene,
    willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions
  ) {
    guard let windowScene = scene as? UIWindowScene else { return }
    let win = UIWindow(windowScene: windowScene)
    let splashVC = SplashViewController()
    win.rootViewController = splashVC
    win.makeKeyAndVisible()
    window = win
    if let appDelegate = UIApplication.shared.delegate as? AppDelegate {
      appDelegate.window = win
    }
  }
}

private final class SplashViewController: UIViewController {
  private static let channelName = "${config.channelName}"
  private static let minSplashDuration: TimeInterval = $minSec
  private static let maxSplashTimeout: TimeInterval = $maxSec
  private static let progressAnimDuration: TimeInterval = $animSec
  private static let showProgressBar = $showBar
  private static let showPercentText = $showPercent

  private let percentLabel = UILabel()
  private let trackView = UIView()
  private let fillView = UIView()
  private var fillWidthConstraint: NSLayoutConstraint?

  private var flutterEngine: FlutterEngine?
  private var splashChannel: FlutterMethodChannel?
  private var hasStartedEngine = false

  private let startTime = Date()
  private var targetProgress: Double = 0
  private var displayedProgress: Double = 0
  private var animStartProgress: Double = 0
  private var animStartTime: CFTimeInterval = 0
  private var displayLink: CADisplayLink?
  private var timeoutWorkItem: DispatchWorkItem?
  private var hideWorkItem: DispatchWorkItem?
  private var isTransitioning = false

  deinit {
    cleanup()
  }

  override func viewDidLoad() {
    super.viewDidLoad()
    setupViews()
    scheduleTimeout()
  }

  override func viewDidAppear(_ animated: Bool) {
    super.viewDidAppear(animated)
    guard !hasStartedEngine else { return }
    hasStartedEngine = true
    startFlutterEngine()
  }

  override func viewDidLayoutSubviews() {
    super.viewDidLayoutSubviews()
    applyDisplayedProgress(displayedProgress)
  }

  private func setupViews() {
    view.backgroundColor = $bg

    let logoImageView = UIImageView(image: UIImage(named: "$image"))
    logoImageView.contentMode = .scaleAspectFit
    logoImageView.translatesAutoresizingMaskIntoConstraints = false
    view.addSubview(logoImageView)

    var constraints: [NSLayoutConstraint] = [
      logoImageView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
      logoImageView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
      logoImageView.widthAnchor.constraint(equalToConstant: 120),
      logoImageView.heightAnchor.constraint(equalToConstant: 120),
    ]

    if Self.showProgressBar {
      trackView.backgroundColor = $track
      trackView.layer.cornerRadius = 2
      trackView.clipsToBounds = true
      trackView.translatesAutoresizingMaskIntoConstraints = false
      view.addSubview(trackView)

      fillView.backgroundColor = $fill
      fillView.layer.cornerRadius = 2
      fillView.translatesAutoresizingMaskIntoConstraints = false
      trackView.addSubview(fillView)

      let widthConstraint = fillView.widthAnchor.constraint(equalToConstant: 0)
      fillWidthConstraint = widthConstraint

      constraints.append(contentsOf: [
        trackView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: ${config.progressHorizontalPadding}),
        trackView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -${config.progressHorizontalPadding}),
        trackView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -${config.progressBottomMargin}),
        trackView.heightAnchor.constraint(equalToConstant: 4),
        fillView.leadingAnchor.constraint(equalTo: trackView.leadingAnchor),
        fillView.topAnchor.constraint(equalTo: trackView.topAnchor),
        fillView.bottomAnchor.constraint(equalTo: trackView.bottomAnchor),
        widthConstraint,
      ])
    }

    if Self.showPercentText {
      percentLabel.text = "0%"
      percentLabel.textAlignment = .center
      percentLabel.font = .monospacedDigitSystemFont(ofSize: 12, weight: .regular)
      percentLabel.textColor = $text
      percentLabel.translatesAutoresizingMaskIntoConstraints = false
      view.addSubview(percentLabel)

      let bottomAnchor = Self.showProgressBar
        ? trackView.topAnchor
        : view.safeAreaLayoutGuide.bottomAnchor
      let bottomOffset: CGFloat = Self.showProgressBar ? -8 : -${config.progressBottomMargin}
      constraints.append(contentsOf: [
        percentLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
        percentLabel.bottomAnchor.constraint(equalTo: bottomAnchor, constant: bottomOffset),
      ])
    }

    NSLayoutConstraint.activate(constraints)
  }

  private func startFlutterEngine() {
    let engine = FlutterEngine(name: "main_flutter_engine")
    flutterEngine = engine

    updateProgress(10)
    engine.run()
    GeneratedPluginRegistrant.register(with: engine)

    let channel = FlutterMethodChannel(
      name: Self.channelName,
      binaryMessenger: engine.binaryMessenger
    )
    channel.setMethodCallHandler { [weak self] call, result in
      switch call.method {
      case "setProgress":
        let progress = (call.arguments as? NSNumber)?.intValue ?? 0
        self?.updateProgress(progress)
        result(nil)
      case "hideSplash":
        self?.updateProgress(100)
        result(nil)
        self?.hideWhenReady()
      default:
        result(FlutterMethodNotImplemented)
      }
    }
    splashChannel = channel
  }

  private func updateProgress(_ progress: Int) {
    let clamped = Double(max(0, min(100, progress)))
    guard clamped > targetProgress else { return }
    targetProgress = clamped
    animStartProgress = displayedProgress
    animStartTime = CACurrentMediaTime()

    if displayLink == nil {
      let link = CADisplayLink(target: self, selector: #selector(onTick))
      link.add(to: .main, forMode: .common)
      displayLink = link
    }
  }

  @objc private func onTick() {
    let elapsed = CACurrentMediaTime() - animStartTime
    let rawT = min(1.0, elapsed / Self.progressAnimDuration)
    let easedT = 1.0 - pow(1.0 - rawT, 2.0)
    let current = animStartProgress + (targetProgress - animStartProgress) * easedT
    applyDisplayedProgress(current)

    if rawT >= 1.0 {
      displayLink?.invalidate()
      displayLink = nil
    }
  }

  private func applyDisplayedProgress(_ value: Double) {
    displayedProgress = value
    if Self.showPercentText {
      percentLabel.text = "\\(Int(value.rounded()))%"
    }
    if Self.showProgressBar {
      let trackWidth = trackView.bounds.width
      fillWidthConstraint?.constant = trackWidth * CGFloat(value / 100.0)
    }
  }

  private func scheduleTimeout() {
    let item = DispatchWorkItem { [weak self] in
      self?.openFlutterScreen()
    }
    timeoutWorkItem = item
    DispatchQueue.main.asyncAfter(deadline: .now() + Self.maxSplashTimeout, execute: item)
  }

  private func hideWhenReady() {
    timeoutWorkItem?.cancel()
    timeoutWorkItem = nil

    let elapsed = Date().timeIntervalSince(startTime)
    let remainingMin = Self.minSplashDuration - elapsed
    let wait = max(remainingMin, Self.progressAnimDuration)

    hideWorkItem?.cancel()
    let item = DispatchWorkItem { [weak self] in
      self?.openFlutterScreen()
    }
    hideWorkItem = item
    DispatchQueue.main.asyncAfter(deadline: .now() + wait, execute: item)
  }

  private func openFlutterScreen() {
    guard !isTransitioning else { return }
    isTransitioning = true
    cleanup()
    splashChannel?.setMethodCallHandler(nil)

    guard let engine = flutterEngine, let win = view.window else { return }
    let splashCover = view.snapshotView(afterScreenUpdates: false)
    let flutterVC = FlutterViewController(engine: engine, nibName: nil, bundle: nil)
    flutterVC.splashScreenView = UIView()
    win.rootViewController = flutterVC

    if let cover = splashCover {
      cover.frame = win.bounds
      cover.autoresizingMask = [.flexibleWidth, .flexibleHeight]
      win.addSubview(cover)
      flutterVC.setFlutterViewDidRenderCallback {
        cover.removeFromSuperview()
      }
    }
  }

  private func cleanup() {
    displayLink?.invalidate()
    displayLink = nil
    timeoutWorkItem?.cancel()
    timeoutWorkItem = nil
    hideWorkItem?.cancel()
    hideWorkItem = nil
  }
}
''';
  }

  static String updateInfoPlist(String plist) {
    final updated = plist.replaceAll(
      RegExp(r'\s*<key>UISceneStoryboardFile</key>\s*<string>[^<]*</string>'),
      '',
    );

    if (updated.contains('<key>UIApplicationSceneManifest</key>')) {
      return updated.replaceAllMapped(
        RegExp(
          r'(<key>UISceneDelegateClassName</key>\s*<string>)[^<]*(</string>)',
        ),
        (m) =>
            '${m.group(1)}\$(PRODUCT_MODULE_NAME).SceneDelegate${m.group(2)}',
      );
    }

    const sceneManifest = '''
\t<key>UIApplicationSceneManifest</key>
\t<dict>
\t\t<key>UIApplicationSupportsMultipleScenes</key>
\t\t<false/>
\t\t<key>UISceneConfigurations</key>
\t\t<dict>
\t\t\t<key>UIWindowSceneSessionRoleApplication</key>
\t\t\t<array>
\t\t\t\t<dict>
\t\t\t\t\t<key>UISceneConfigurationName</key>
\t\t\t\t\t<string>Default Configuration</string>
\t\t\t\t\t<key>UISceneDelegateClassName</key>
\t\t\t\t\t<string>\$(PRODUCT_MODULE_NAME).SceneDelegate</string>
\t\t\t\t</dict>
\t\t\t</array>
\t\t</dict>
\t</dict>
</dict>
</plist>''';

    return updated.replaceFirst(
      RegExp(r'</dict>\s*</plist>\s*$'),
      '$sceneManifest\n',
    );
  }

  static String _uiColorLiteral(String hex) {
    final c = SplashConfig.parseHexRgb(hex);
    return 'UIColor(red: ${c.r} / 255, green: ${c.g} / 255, blue: ${c.b} / 255, alpha: 1)';
  }

  /// Generates iOS native splash files from a [SplashScreenIr] tree.
  static List<String> generateFromIr({
    required String projectRoot,
    required SplashConfig config,
    required SplashScreenIr ir,
    required AssetMapping assets,
    SplashScreenIr? darkIr,
    Map<String, ({SplashScreenIr ir, AssetMapping assets})>? flavorIrs,
  }) {
    final iosDir = Directory('$projectRoot/ios/Runner');
    if (!iosDir.existsSync()) {
      throw StateError('iOS Runner directory not found at ${iosDir.path}');
    }

    final written = <String>[];
    _resolveIosImageName(
      iosDir.path,
      config.iosLaunchImageName,
    );

    _writeStoryboardBoxImages(
        iosDirPath: iosDir.path, ir: ir, written: written,);
    final defaultTextImages = _writeStoryboardTextImages(
      iosDirPath: iosDir.path,
      ir: ir,
      assets: assets,
      written: written,
    );
    final defaultPrebaked = _prebakeStoryboardFrostedBg(
      projectRoot: projectRoot,
      iosDirPath: iosDir.path,
      ir: ir,
      flavorTag: 'default',
      written: written,
      imageOptimizer: config.imageOptimizer,
    );
    final storyboardFile =
        File('${iosDir.path}/Base.lproj/LaunchScreen.storyboard')
          ..parent.createSync(recursive: true)
          ..writeAsStringSync(
            IosIrRenderer.buildLaunchScreenStoryboard(
              ir: ir,
              assets: assets,
              prebakedBgName: defaultPrebaked,
              textImages: defaultTextImages,
            ),
          );
    written.add(storyboardFile.path);

    if (flavorIrs != null) {
      for (final entry in flavorIrs.entries) {
        final flavorSb = File(
          '${iosDir.path}/LaunchScreen-${entry.key}.storyboard',
        );
        _writeStoryboardBoxImages(
          iosDirPath: iosDir.path,
          ir: entry.value.ir,
          written: written,
        );
        final flavorTextImages = _writeStoryboardTextImages(
          iosDirPath: iosDir.path,
          ir: entry.value.ir,
          assets: entry.value.assets,
          written: written,
        );
        final flavorPrebaked = _prebakeStoryboardFrostedBg(
          projectRoot: projectRoot,
          iosDirPath: iosDir.path,
          ir: entry.value.ir,
          flavorTag: entry.key,
          written: written,
          imageOptimizer: config.imageOptimizer,
        );
        if (flavorSb.existsSync()) {
          flavorSb.writeAsStringSync(
            IosIrRenderer.buildLaunchScreenStoryboard(
              ir: entry.value.ir,
              assets: entry.value.assets,
              prebakedBgName: flavorPrebaked,
              textImages: flavorTextImages,
            ),
          );
          written.add(flavorSb.path);
        }
      }
    }

    final overlay = IosIrRenderer.buildSplashOverlaySwift(
      config: config,
      ir: ir,
      assets: assets,
      darkIr: darkIr,
      flavorIrs: flavorIrs,
    );
    if (darkIr != null) {
      final colorsetDir =
          Directory('${iosDir.path}/Assets.xcassets/splash_bg.colorset')
            ..createSync(recursive: true);
      final lightHex = ir.backgroundColor;
      final darkHex = darkIr.backgroundColor;
      final colorsetFile = File('${colorsetDir.path}/Contents.json')
        ..writeAsStringSync('''
{
  "colors": [
    {
      "color": {
        "color-space": "srgb",
        "components": {
          "alpha": "${(lightHex.alpha / 255.0).toStringAsFixed(3)}",
          "blue": "${(lightHex.blue / 255.0).toStringAsFixed(3)}",
          "green": "${(lightHex.green / 255.0).toStringAsFixed(3)}",
          "red": "${(lightHex.red / 255.0).toStringAsFixed(3)}"
        }
      },
      "idiom": "universal"
    },
    {
      "appearances": [
        {
          "appearance": "luminosity",
          "value": "dark"
        }
      ],
      "color": {
        "color-space": "srgb",
        "components": {
          "alpha": "${(darkHex.alpha / 255.0).toStringAsFixed(3)}",
          "blue": "${(darkHex.blue / 255.0).toStringAsFixed(3)}",
          "green": "${(darkHex.green / 255.0).toStringAsFixed(3)}",
          "red": "${(darkHex.red / 255.0).toStringAsFixed(3)}"
        }
      },
      "idiom": "universal"
    }
  ],
  "info": {
    "author": "xcode",
    "version": 1
  }
}
''');
      written.add(colorsetFile.path);
    }
    final appDelegateFile = File('${iosDir.path}/AppDelegate.swift');
    appDelegateFile.writeAsStringSync(
      injectSplashOverlay(
        appDelegateFile.existsSync()
            ? appDelegateFile.readAsStringSync()
            : null,
        overlay,
      ),
    );
    written.add(appDelegateFile.path);

    final infoPlistFile = File('${iosDir.path}/Info.plist');
    if (infoPlistFile.existsSync()) {
      infoPlistFile.writeAsStringSync(
        revertLegacySceneDelegate(infoPlistFile.readAsStringSync()),
      );
      written.add(infoPlistFile.path);
    }

    final catalog = Directory('${iosDir.path}/Assets.xcassets');
    if (catalog.existsSync()) {
      TextImageRenderer.tagSrgb(
        catalog
            .listSync(recursive: true)
            .whereType<File>()
            .where(
              (f) =>
                  f.path.contains('/splash_') &&
                  (f.path.endsWith('.png') || f.path.endsWith('.jpg')),
            )
            .map((f) => f.path),
      );
    }

    return written;
  }

  static const String _defaultAppDelegate = '''
import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
''';

  /// Inserts or replaces the generated splash overlay block in an existing
  /// `AppDelegate.swift`, keeping the app's own code, and makes
  /// `didFinishLaunchingWithOptions` call `SplashOverlay.install()`.
  static String injectSplashOverlay(String? appDelegate, String overlay) {
    var source = appDelegate ?? _defaultAppDelegate;
    final isLegacyGenerated = !source.contains(
          IosIrRenderer.overlayBeginMarker,
        ) &&
        source.contains('class SplashViewController') &&
        source.contains('class SceneDelegate');
    if (isLegacyGenerated) source = _defaultAppDelegate;

    final begin = source.indexOf(IosIrRenderer.overlayBeginMarker);
    final end = source.indexOf(IosIrRenderer.overlayEndMarker);
    if (begin >= 0 && end > begin) {
      source = source.substring(0, begin) +
          overlay.trimRight() +
          source.substring(end + IosIrRenderer.overlayEndMarker.length);
    } else {
      source = '${source.trimRight()}\n\n${overlay.trimRight()}\n';
    }

    if (!source.contains('SplashOverlay.install()')) {
      final launch = RegExp(
        r'didFinishLaunchingWithOptions[^{]*\{',
      ).firstMatch(source);
      if (launch != null) {
        source = source.replaceRange(
          launch.end,
          launch.end,
          '\n    SplashOverlay.install()',
        );
      }
    }
    return source;
  }

  /// Restores `FlutterSceneDelegate` if an older version of this package
  /// replaced it with a generated `SceneDelegate`.
  static String revertLegacySceneDelegate(String plist) {
    const legacy = r'<string>$(PRODUCT_MODULE_NAME).SceneDelegate</string>';
    if (!plist.contains(legacy)) return plist;
    final storyboard = plist.contains('<key>UIMainStoryboardFile</key>')
        ? '\n\t\t\t\t\t<key>UISceneStoryboardFile</key>\n'
            '\t\t\t\t\t<string>Main</string>'
        : '';
    return plist.replaceFirst(
      legacy,
      '<string>FlutterSceneDelegate</string>$storyboard',
    );
  }

  static void _writeStoryboardBoxImages({
    required String iosDirPath,
    required SplashScreenIr ir,
    required List<String> written,
  }) {
    final found = <String, ({double radius, SplashColor color})>{};

    void walk(SplashNode n) {
      switch (n) {
        case DecoratedBoxNode(:final color, :final borderRadius, :final child):
          if (color != null && borderRadius > 0) {
            found[IosIrRenderer.boxImageName(borderRadius, color)] =
                (radius: borderRadius, color: color);
          }
          if (child != null) walk(child);
        case SafeAreaNode(:final child):
        case CenterNode(:final child):
        case AlignNode(:final child):
        case ExpandedNode(:final child):
        case SizedBoxNode(:final child):
        case PaddingNode(:final child):
        case ClipRRectNode(:final child):
        case BlurNode(:final child):
          if (child != null) walk(child);
        case PositionedNode(:final child):
          walk(child);
        case StackNode(:final children):
        case ColumnNode(:final children):
        case RowNode(:final children):
          children.forEach(walk);
        default:
          break;
      }
    }

    walk(ir.root);

    for (final entry in found.entries) {
      final name = entry.key;
      final r = entry.value.radius.round();
      final c = entry.value.color;
      const outScale = 3;
      const ss = 4; // supersampling for smooth anti-aliased corners
      final px = (2 * r + 1) * outScale;
      final big = px * ss;
      final canvas = img.Image(width: big, height: big, numChannels: 4);
      img.fillRect(
        canvas,
        x1: 0,
        y1: 0,
        x2: big - 1,
        y2: big - 1,
        color: img.ColorRgba8(c.red, c.green, c.blue, c.alpha),
        radius: r * outScale * ss,
      );
      final small = img.copyResize(
        canvas,
        width: px,
        height: px,
        interpolation: img.Interpolation.average,
      );
      final setDir = Directory('$iosDirPath/Assets.xcassets/$name.imageset')
        ..createSync(recursive: true);
      final png = File('${setDir.path}/$name.png')
        ..writeAsBytesSync(img.encodePng(small));
      final json = File('${setDir.path}/Contents.json')..writeAsStringSync('''
{
  "images" : [
    {
      "filename" : "$name.png",
      "idiom" : "universal",
      "scale" : "3x",
      "resizing" : {
        "mode" : "9-part",
        "center" : {
          "mode" : "tile",
          "width" : $outScale,
          "height" : $outScale
        },
        "cap-insets" : {
          "bottom" : ${r * outScale},
          "top" : ${r * outScale},
          "right" : ${r * outScale},
          "left" : ${r * outScale}
        }
      }
    }
  ],
  "info" : {
    "author" : "xcode",
    "version" : 1
  }
}
''');
      written
        ..add(png.path)
        ..add(json.path);
    }
  }

  static Map<SplashNode, TextImage> _writeStoryboardTextImages({
    required String iosDirPath,
    required SplashScreenIr ir,
    required AssetMapping assets,
    required List<String> written,
  }) {
    final out = <SplashNode, TextImage>{};
    if (!TextImageRenderer.available) return out;
    final refDesign = ir.screenUtil?.designWidth ?? 393.0;

    void walk(SplashNode n, double avail) {
      switch (n) {
        case TextNode(:final text, :final style):
          final family = style.fontFamily;
          final fontKey = '$family|${style.fontWeight}';
          final res = family == null ? null : assets.iosFonts[fontKey];
          if (res == null) return;
          final size = IosIrRenderer.storyboardFontSize(ir, n);
          final ls = style.letterSpacing ?? 0;
          final wrapW = avail * 393 / refDesign;
          final name = TextImageRenderer.imageName(
            text: '$text|w${wrapW.round()}',
            fontKey: fontKey,
            fontSize: size,
            letterSpacing: ls,
            height: style.height,
            color: style.color,
          );
          final setDir = Directory('$iosDirPath/Assets.xcassets/$name.imageset')
            ..createSync(recursive: true);
          final png = File('${setDir.path}/$name.png');
          final dims = TextImageRenderer.render(
            fontPath: '$iosDirPath/Assets.xcassets/$res.dataset/$res.otf',
            text: text,
            fontSize: size,
            letterSpacing: ls,
            height: style.height,
            color: style.color,
            outPath: png.path,
            maxWidth: wrapW,
          );
          if (dims == null) {
            setDir.deleteSync(recursive: true);
            return;
          }
          final json = File('${setDir.path}/Contents.json')
            ..writeAsStringSync('''
{
  "images" : [
    {
      "filename" : "$name.png",
      "idiom" : "universal",
      "scale" : "3x"
    }
  ],
  "info" : {
    "author" : "xcode",
    "version" : 1
  }
}
''');
          written
            ..add(png.path)
            ..add(json.path);
          out[n] = (name: name, width: dims.width, height: dims.height);
        case PaddingNode(:final child, :final padding):
          if (child != null) {
            walk(child, avail - padding.left - padding.right);
          }
        case PositionedNode(:final child, :final left, :final right):
          walk(child, avail - (left ?? 0) - (right ?? 0));
        case SizedBoxNode(:final child, :final width):
          if (child != null) {
            walk(child, width != null && width.isFinite ? width : avail);
          }
        case SafeAreaNode(:final child):
        case CenterNode(:final child):
        case AlignNode(:final child):
        case ExpandedNode(:final child):
        case ClipRRectNode(:final child):
        case BlurNode(:final child):
        case DecoratedBoxNode(:final child):
          if (child != null) walk(child, avail);
        case RowNode(:final children):
          var fixed = 0.0;
          for (final c in children) {
            if (c is SizedBoxNode && c.width != null && c.width!.isFinite) {
              fixed += c.width!;
            } else if (c is ImageAssetNode) {
              fixed += c.width ?? 0;
            } else if (c is SvgAssetNode) {
              fixed += c.width ?? 24;
            }
          }
          for (final c in children) {
            walk(c, avail - fixed);
          }
        case StackNode(:final children):
        case ColumnNode(:final children):
          for (final c in children) {
            walk(c, avail);
          }
        default:
          break;
      }
    }

    walk(ir.root, refDesign);
    return out;
  }

  static String? _prebakeStoryboardFrostedBg({
    required String projectRoot,
    required String iosDirPath,
    required SplashScreenIr ir,
    required String flavorTag,
    required List<String> written,
    ImageOptimizerOptions imageOptimizer = const ImageOptimizerOptions(),
  }) {
    ImageAssetNode? bgNode;
    BlurNode? blurNode;
    DecoratedBoxNode? boxNode;
    double padLeft = 40;
    double padRight = 40;
    double clipRadius = 38;

    void walk(SplashNode n, {bool inBlur = false, double? pL, double? pR}) {
      switch (n) {
        case ImageAssetNode() when n.fit == 'cover' && bgNode == null:
          bgNode = n;
        case PaddingNode(:final padding, :final child):
          if (child != null) {
            walk(child, inBlur: inBlur, pL: padding.left, pR: padding.right);
          }
        case ClipRRectNode(:final borderRadius, :final child):
          if (borderRadius > 0) clipRadius = borderRadius;
          if (child != null) walk(child, inBlur: inBlur, pL: pL, pR: pR);
        case BlurNode(:final child):
          blurNode ??= n;
          if (pL != null) padLeft = pL;
          if (pR != null) padRight = pR;
          if (child != null) walk(child, inBlur: true);
        case DecoratedBoxNode(:final child) when inBlur && boxNode == null:
          boxNode = n;
          if (child != null) walk(child, inBlur: true);
        case SafeAreaNode(:final child):
        case CenterNode(:final child):
        case AlignNode(:final child):
        case ExpandedNode(:final child):
        case SizedBoxNode(:final child):
          if (child != null) walk(child, inBlur: inBlur, pL: pL, pR: pR);
        case PositionedNode(:final child):
          walk(child, inBlur: inBlur, pL: pL, pR: pR);
        case StackNode(:final children):
        case ColumnNode(:final children):
        case RowNode(:final children):
          for (final c in children) {
            walk(c, inBlur: inBlur, pL: pL, pR: pR);
          }
        default:
          break;
      }
    }

    walk(ir.root);
    if (bgNode == null || blurNode == null) return null;

    final bgFile = File('$projectRoot/${bgNode!.assetPath}');
    if (!bgFile.existsSync()) return null;
    final decoded = img.decodeImage(bgFile.readAsBytesSync());
    if (decoded == null) return null;

    const s = 3;
    const w = 402 * s;
    const h = 874 * s;
    // Center-crop cover resize to 786x1704
    final scale = math.max(w / decoded.width, h / decoded.height);
    final rw = (decoded.width * scale).round();
    final rh = (decoded.height * scale).round();
    final resized = img.copyResize(
      decoded,
      width: rw,
      height: rh,
      interpolation: img.Interpolation.linear,
    );
    final canvas = img.copyCrop(
      resized,
      x: (rw - w) ~/ 2,
      y: (rh - h) ~/ 2,
      width: w,
      height: h,
    );

    // Compute card rect (matching Flutter SafeArea + 48 top + Expanded
    // Center + bottom tip)
    final cardX = (padLeft * s).round();
    final cardW = w - ((padLeft + padRight) * s).round();
    const cardH = 279 * s;
    const cardY = 297 * s;
    final rad = (math.max(clipRadius, boxNode?.borderRadius ?? 0) * s).round();

    final frostTmp = '${Directory.systemTemp.path}/fcns_frost_$flavorTag.png';
    final cardTmp = '${Directory.systemTemp.path}/fcns_card_$flavorTag.png';
    final frostTint = boxNode?.color;
    if (TextImageRenderer.frostedCard(
      bgPath: bgFile.path,
      width: w,
      height: h,
      x: cardX,
      y: cardY,
      cardWidth: cardW,
      cardHeight: cardH,
      sigma: (blurNode?.sigmaX ?? 16) * s,
      radius: rad.toDouble(),
      tint: frostTint ?? const SplashColor(0x00FFFFFF),
      outPath: frostTmp,
      cardOutPath: cardTmp,
    )) {
      final baked = img.decodePng(File(frostTmp).readAsBytesSync());
      final cardBytes = File(cardTmp).readAsBytesSync();
      File(frostTmp).deleteSync();
      File(cardTmp).deleteSync();
      if (baked != null) {
        _writeCardImage(
          bytes: cardBytes,
          iosDirPath: iosDirPath,
          flavorTag: flavorTag,
          written: written,
        );
        return _writeFrostedBg(
          canvas: baked,
          iosDirPath: iosDirPath,
          flavorTag: flavorTag,
          written: written,
          imageOptimizer: imageOptimizer,
        );
      }
    }

    const margin = 48;
    final mx = math.max(0, cardX - margin);
    final my = math.max(0, cardY - margin);
    final mw = math.min(w - mx, cardW + margin * 2);
    final mh = math.min(h - my, cardH + margin * 2);
    final cropped = img.copyCrop(canvas, x: mx, y: my, width: mw, height: mh);
    final small = img.copyResize(
      cropped,
      width: math.max(1, mw ~/ 4),
      height: math.max(1, mh ~/ 4),
      interpolation: img.Interpolation.linear,
    );
    final smallBlur = img.gaussianBlur(
      small,
      radius: math.max(1, ((blurNode?.sigmaX ?? 16) * s * 2 / 4).round()),
    );
    final blurred = img.copyResize(
      smallBlur,
      width: mw,
      height: mh,
      interpolation: img.Interpolation.linear,
    );

    final tint = boxNode?.color;
    final ta = tint != null ? tint.alpha / 255.0 : 0.0;
    final tr = tint?.red ?? 255;
    final tg = tint?.green ?? 255;
    final tb = tint?.blue ?? 255;

    final card = img.Image(width: cardW, height: cardH, numChannels: 4);
    for (var py = 0; py < cardH; py++) {
      for (var px = 0; px < cardW; px++) {
        // Rounded rect hit test
        var inside = true;
        if (rad > 0) {
          final dx = px < rad
              ? rad - px
              : (px >= cardW - rad ? px - (cardW - rad - 1) : 0);
          final dy = py < rad
              ? rad - py
              : (py >= cardH - rad ? py - (cardH - rad - 1) : 0);
          if (dx > 0 && dy > 0 && dx * dx + dy * dy > rad * rad) {
            inside = false;
          }
        }
        if (!inside) continue;
        final bp = blurred.getPixel(cardX - mx + px, cardY - my + py);
        final nr = (bp.r * (1 - ta) + tr * ta).round().clamp(0, 255);
        final ng = (bp.g * (1 - ta) + tg * ta).round().clamp(0, 255);
        final nb = (bp.b * (1 - ta) + tb * ta).round().clamp(0, 255);
        card.setPixelRgba(px, py, nr, ng, nb, 255);
      }
    }

    _writeCardImage(
      bytes: img.encodePng(card),
      iosDirPath: iosDirPath,
      flavorTag: flavorTag,
      written: written,
    );

    return _writeFrostedBg(
      canvas: canvas,
      iosDirPath: iosDirPath,
      flavorTag: flavorTag,
      written: written,
      imageOptimizer: imageOptimizer,
    );
  }

  static void _writeCardImage({
    required List<int> bytes,
    required String iosDirPath,
    required String flavorTag,
    required List<String> written,
  }) {
    final cleanTag = flavorTag.replaceAll(RegExp('[^a-zA-Z0-9_]'), '_');
    final imgName = 'splash_sb_bg_${cleanTag}_card';
    final dir = Directory('$iosDirPath/Assets.xcassets/$imgName.imageset')
      ..createSync(recursive: true);
    final png = File('${dir.path}/$imgName.png')..writeAsBytesSync(bytes);
    final json = File('${dir.path}/Contents.json')
      ..writeAsStringSync('''
{
  "images" : [
    {
      "filename" : "$imgName.png",
      "idiom" : "universal",
      "scale" : "3x"
    }
  ],
  "info" : {
    "author" : "xcode",
    "version" : 1
  }
}
''');
    written
      ..add(png.path)
      ..add(json.path);
  }

  static String _writeFrostedBg({
    required img.Image canvas,
    required String iosDirPath,
    required String flavorTag,
    required List<String> written,
    required ImageOptimizerOptions imageOptimizer,
  }) {
    final cleanTag = flavorTag.replaceAll(RegExp('[^a-zA-Z0-9_]'), '_');
    final imgName = 'splash_sb_bg_$cleanTag';
    final imgSetDir = Directory('$iosDirPath/Assets.xcassets/$imgName.imageset')
      ..createSync(recursive: true);
    final asJpeg = imageOptimizer.enabled &&
        imageOptimizer.iosFormat != 'png' &&
        (!canvas.hasAlpha || !canvas.any((px) => px.a < px.maxChannelValue));
    final fileExt = asJpeg ? 'jpg' : 'png';
    for (final stale in ['png', 'jpg']) {
      final f = File('${imgSetDir.path}/$imgName.$stale');
      if (f.existsSync()) f.deleteSync();
    }
    final outFile = File('${imgSetDir.path}/$imgName.$fileExt')
      ..writeAsBytesSync(
        asJpeg
            ? img.encodeJpg(
                canvas,
                quality: imageOptimizer.iosQuality ?? imageOptimizer.quality,
              )
            : img.encodePng(canvas),
      );
    final jsonFile = File('${imgSetDir.path}/Contents.json')
      ..writeAsStringSync('''
{
  "images" : [
    {
      "filename" : "$imgName.$fileExt",
      "idiom" : "universal",
      "scale" : "2x"
    }
  ],
  "info" : {
    "author" : "xcode",
    "version" : 1
  }
}
''');
    written
      ..add(outFile.path)
      ..add(jsonFile.path);
    return imgName;
  }

  /// Removes generated iOS splash assets/storyboards and reverts
  /// `AppDelegate.swift` and `Base.lproj/LaunchScreen.storyboard`.
  static List<String> remove(String projectRoot) {
    final affected = <String>[];
    final iosDir = Directory('$projectRoot/ios/Runner');
    if (!iosDir.existsSync()) return affected;

    for (final entity in iosDir.listSync().whereType<File>()) {
      final name = entity.uri.pathSegments.last;
      if (name.startsWith('LaunchScreen-') && name.endsWith('.storyboard')) {
        entity.deleteSync();
        affected.add(entity.path);
      }
    }

    final assetsDir = Directory('${iosDir.path}/Assets.xcassets');
    if (assetsDir.existsSync()) {
      for (final entity in assetsDir.listSync().whereType<Directory>()) {
        final dirName =
            entity.uri.pathSegments.where((s) => s.isNotEmpty).lastOrNull;
        if (dirName != null &&
            dirName.startsWith('splash_') &&
            (dirName.endsWith('.imageset') || dirName.endsWith('.colorset'))) {
          entity.deleteSync(recursive: true);
          affected.add(entity.path);
        }
      }
    }

    final storyboardFile = File('${iosDir.path}/Base.lproj/LaunchScreen.storyboard');
    if (storyboardFile.existsSync()) {
      storyboardFile.writeAsStringSync(_defaultLaunchScreenStoryboard);
      affected.add(storyboardFile.path);
    }

    final appDelegateFile = File('${iosDir.path}/AppDelegate.swift');
    if (appDelegateFile.existsSync()) {
      final before = appDelegateFile.readAsStringSync();
      final after = revertSplashOverlay(before);
      if (after != before) {
        appDelegateFile.writeAsStringSync(after);
        affected.add(appDelegateFile.path);
      }
    }

    final infoPlistFile = File('${iosDir.path}/Info.plist');
    if (infoPlistFile.existsSync()) {
      final before = infoPlistFile.readAsStringSync();
      final after = revertLegacySceneDelegate(before);
      if (after != before) {
        infoPlistFile.writeAsStringSync(after);
        affected.add(infoPlistFile.path);
      }
    }

    return affected;
  }

  /// Removes the generated `SplashOverlay` block and `SplashOverlay.install()`
  /// call from `AppDelegate.swift`.
  static String revertSplashOverlay(String appDelegate) {
    final isLegacyGenerated = !appDelegate.contains(
          IosIrRenderer.overlayBeginMarker,
        ) &&
        appDelegate.contains('class SplashViewController') &&
        appDelegate.contains('class SceneDelegate');
    if (isLegacyGenerated) return _defaultAppDelegate;

    var source = appDelegate.replaceAll(
      RegExp(r'\n?[ \t]*SplashOverlay\.install\(\)[ \t]*'),
      '',
    );

    final begin = source.indexOf(IosIrRenderer.overlayBeginMarker);
    final end = source.indexOf(IosIrRenderer.overlayEndMarker);
    if (begin >= 0 && end > begin) {
      final before = source.substring(0, begin).trimRight();
      final after = source
          .substring(end + IosIrRenderer.overlayEndMarker.length)
          .trimLeft();
      source = after.isEmpty ? '$before\n' : '$before\n\n$after';
    }
    return source;
  }

  static const String _defaultLaunchScreenStoryboard = '''
<?xml version="1.0" encoding="UTF-8" standalone="no"?>
<document type="com.apple.InterfaceBuilder3.CocoaTouch.Storyboard.XIB" version="3.0" toolsVersion="12121" systemVersion="16G29" targetRuntime="iOS.CocoaTouch" propertyAccessControl="none" useAutolayout="YES" launchScreen="YES" useTraitCollections="YES" colorMatched="YES" initialViewController="01J-lp-oVM">
    <dependencies>
        <deployment identifier="iOS"/>
        <plugIn identifier="com.apple.InterfaceBuilder.IBCocoaTouchPlugin" version="12089"/>
    </dependencies>
    <scenes>
        <!--View Controller-->
        <scene sceneID="EHf-IW-A2E">
            <objects>
                <viewController id="01J-lp-oVM" sceneMemberID="viewController">
                    <layoutGuides>
                        <viewControllerLayoutGuide type="top" id="Ydg-fD-yQy"/>
                        <viewControllerLayoutGuide type="bottom" id="xbc-2k-c8Z"/>
                    </layoutGuides>
                    <view key="view" contentMode="scaleToFill" id="Ze5-6b-2t3">
                        <rect key="frame" x="0.0" y="0.0" width="375" height="667"/>
                        <autoresizingMask key="autoresizingMask" widthSizable="YES" heightSizable="YES"/>
                        <color key="backgroundColor" red="1" green="1" blue="1" alpha="1" colorSpace="custom" customColorSpace="sRGB"/>
                    </view>
                </viewController>
                <placeholder placeholderIdentifier="IBFirstResponder" id="iYj-Kq-Ea1" userLabel="First Responder" sceneMemberID="firstResponder"/>
            </objects>
            <point key="canvasLocation" x="53" y="375"/>
        </scene>
    </scenes>
</document>
''';
}
