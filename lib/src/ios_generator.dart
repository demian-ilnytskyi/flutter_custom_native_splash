import 'dart:io';

import 'package:flutter_custom_native_splash/src/asset_copier.dart';
import 'package:flutter_custom_native_splash/src/config.dart';
import 'package:flutter_custom_native_splash/src/ios_ir_renderer.dart';
import 'package:flutter_custom_native_splash/src/splash_ir.dart';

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

    final storyboardFile =
        File('${iosDir.path}/Base.lproj/LaunchScreen.storyboard')
          ..parent.createSync(recursive: true)
          ..writeAsStringSync(
            IosIrRenderer.buildLaunchScreenStoryboard(
              ir: ir,
              assets: assets,
            ),
          );
    written.add(storyboardFile.path);

    if (flavorIrs != null) {
      for (final entry in flavorIrs.entries) {
        final flavorSb = File(
          '${iosDir.path}/LaunchScreen-${entry.key}.storyboard',
        );
        if (flavorSb.existsSync()) {
          flavorSb.writeAsStringSync(
            IosIrRenderer.buildLaunchScreenStoryboard(
              ir: entry.value.ir,
              assets: entry.value.assets,
            ),
          );
          written.add(flavorSb.path);
        }
      }
    }

    final appDelegateFile = File('${iosDir.path}/AppDelegate.swift')
      ..writeAsStringSync(
        IosIrRenderer.buildAppDelegateSwift(
          config: config,
          ir: ir,
          assets: assets,
          flavorIrs: flavorIrs,
        ),
      );
    written.add(appDelegateFile.path);

    final infoPlistFile = File('${iosDir.path}/Info.plist');
    if (infoPlistFile.existsSync()) {
      final updated = updateInfoPlist(infoPlistFile.readAsStringSync());
      infoPlistFile.writeAsStringSync(updated);
      written.add(infoPlistFile.path);
    }

    return written;
  }
}
