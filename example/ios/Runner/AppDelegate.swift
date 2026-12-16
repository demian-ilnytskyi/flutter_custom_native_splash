import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    SplashOverlay.install()
    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}

// BEGIN flutter_custom_native_splash (generated, do not edit)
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
          .compactMap { $0 as? UIWindowScene }
          .flatMap { $0.windows }
      } else {
        windows = UIApplication.shared.windows
      }
      guard let window = windows.first(where: { $0.rootViewController is FlutterViewController })
              ?? windows.first(where: { $0.isKeyWindow }),
            let fvc = window.rootViewController as? FlutterViewController else { return }
      for token in observers {
        NotificationCenter.default.removeObserver(token)
      }
      observers.removeAll()
      fvc.splashScreenView = nil
      if _isDebugAssertConfiguration() {
      if false,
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
  private let nativeMax: CGFloat = 100.0 / 100.0
  private lazy var targetProgress: CGFloat = min(0.85, nativeMax)
  private var lastTickTime: CFTimeInterval = 0
  private var displayLink: CADisplayLink?
  private var lastSentPercent: Int = -1
  private var minDurationElapsed = false
  private var flutterReady = false
  private var hasTransitioned = false
  private var isPreviewFrozen = false
  private let debugHoldNative: Bool = {
    return _isDebugAssertConfiguration() && false
  }()
  private var channel: FlutterMethodChannel?
  private var lastBlurRect: CGRect = .zero

  private let minDuration: TimeInterval = 0.000
  private let maxTimeout: TimeInterval = 8.000
  private let progressAnimDuration: TimeInterval = 0.220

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
        percentLabel?.text = "\(clamped)%"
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

  private let blurFadeDuration: TimeInterval = 0.0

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
    let bid = (Bundle.main.bundleIdentifier ?? "").lowercased()
    if bid.contains("basic") { setupUI_basic() }
    else if bid.contains("basic_2") { setupUI_basic_2() }
    else { setupUI_basic() }
  }

  private func setupUI_basic() {
    view.backgroundColor = UIColor(red: 250 / 255.0, green: 248 / 255.0, blue: 255 / 255.0, alpha: 1.000)
    let box0 = UIView()
    box0.translatesAutoresizingMaskIntoConstraints = false
    box0.backgroundColor = UIColor(red: 250 / 255.0, green: 248 / 255.0, blue: 255 / 255.0, alpha: 1.000)
    view.addSubview(box0)
    let stackView1 = UIStackView()
    stackView1.translatesAutoresizingMaskIntoConstraints = false
    stackView1.axis = .vertical
    stackView1.alignment = .center
    box0.addSubview(stackView1)
    NSLayoutConstraint.activate([stackView1.leadingAnchor.constraint(equalTo: box0.leadingAnchor), stackView1.trailingAnchor.constraint(equalTo: box0.trailingAnchor), stackView1.topAnchor.constraint(equalTo: box0.topAnchor), stackView1.bottomAnchor.constraint(equalTo: box0.bottomAnchor)])
    let pad2 = UIView()
    pad2.translatesAutoresizingMaskIntoConstraints = false
    stackView1.addArrangedSubview(pad2)
    let lbl3 = UILabel()
    lbl3.translatesAutoresizingMaskIntoConstraints = false
    lbl3.text = "Custom Native Splash Example"
    lbl3.textAlignment = .left
    lbl3.numberOfLines = 0
    lbl3.textColor = UIColor(red: 29 / 255.0, green: 27 / 255.0, blue: 32 / 255.0, alpha: 1.000)
    lbl3.font = .systemFont(ofSize: 22.0, weight: .regular)
    do {
      let ps = NSMutableParagraphStyle()
      ps.minimumLineHeight = (22.0 * 1.2727272727272727)
      ps.maximumLineHeight = (22.0 * 1.2727272727272727)
      ps.alignment = .left
      lbl3.attributedText = NSAttributedString(string: "Custom Native Splash Example", attributes: [.font: lbl3.font as Any, .foregroundColor: lbl3.textColor as Any, .paragraphStyle: ps, .kern: 0.0, .baselineOffset: ((22.0 * 1.2727272727272727) - lbl3.font.lineHeight) / 4])
    }
    lbl3.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
    pad2.addSubview(lbl3)
    NSLayoutConstraint.activate([lbl3.leadingAnchor.constraint(equalTo: pad2.leadingAnchor, constant: 16.0), lbl3.trailingAnchor.constraint(equalTo: pad2.trailingAnchor, constant: -16.0), lbl3.topAnchor.constraint(equalTo: pad2.topAnchor, constant: 14.0), lbl3.bottomAnchor.constraint(equalTo: pad2.bottomAnchor, constant: -14.0)])
    let exp4 = UIView()
    exp4.translatesAutoresizingMaskIntoConstraints = false
    exp4.setContentHuggingPriority(.defaultLow, for: .vertical)
    exp4.setContentHuggingPriority(.defaultLow, for: .horizontal)
    stackView1.addArrangedSubview(exp4)
    NSLayoutConstraint.activate([exp4.leadingAnchor.constraint(equalTo: stackView1.leadingAnchor), exp4.trailingAnchor.constraint(equalTo: stackView1.trailingAnchor)])
    let pad5 = UIView()
    pad5.translatesAutoresizingMaskIntoConstraints = false
    exp4.addSubview(pad5)
    NSLayoutConstraint.activate([pad5.leadingAnchor.constraint(equalTo: exp4.leadingAnchor), pad5.trailingAnchor.constraint(equalTo: exp4.trailingAnchor), pad5.topAnchor.constraint(equalTo: exp4.topAnchor), pad5.bottomAnchor.constraint(equalTo: exp4.bottomAnchor)])
    let stackView6 = UIStackView()
    stackView6.translatesAutoresizingMaskIntoConstraints = false
    stackView6.axis = .vertical
    stackView6.alignment = .center
    pad5.addSubview(stackView6)
    let lbl7 = UILabel()
    lbl7.translatesAutoresizingMaskIntoConstraints = false
    lbl7.text = "Channel: com.example.example/splash"
    lbl7.textAlignment = .center
    lbl7.numberOfLines = 0
    lbl7.textColor = UIColor(red: 29 / 255.0, green: 27 / 255.0, blue: 32 / 255.0, alpha: 1.000)
    lbl7.font = .systemFont(ofSize: 14.0, weight: .regular)
    do {
      let ps = NSMutableParagraphStyle()
      ps.minimumLineHeight = (14.0 * 1.4285714285714286)
      ps.maximumLineHeight = (14.0 * 1.4285714285714286)
      ps.alignment = .center
      lbl7.attributedText = NSAttributedString(string: "Channel: com.example.example/splash", attributes: [.font: lbl7.font as Any, .foregroundColor: lbl7.textColor as Any, .paragraphStyle: ps, .kern: 0.25, .baselineOffset: ((14.0 * 1.4285714285714286) - lbl7.font.lineHeight) / 4])
    }
    lbl7.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
    stackView6.addArrangedSubview(lbl7)
    let sized8 = UIView()
    sized8.translatesAutoresizingMaskIntoConstraints = false
    stackView6.addArrangedSubview(sized8)
    sized8.heightAnchor.constraint(equalToConstant: 16.0).isActive = true
    let pct9 = UILabel()
    pct9.translatesAutoresizingMaskIntoConstraints = false
    pct9.text = "0%"
    pct9.textAlignment = .center
    pct9.textColor = UIColor(red: 29 / 255.0, green: 27 / 255.0, blue: 32 / 255.0, alpha: 1.000)
    pct9.font = .monospacedDigitSystemFont(ofSize: 36.0, weight: .medium)
    stackView6.addArrangedSubview(pct9)
    self.percentLabel = pct9
    let pad10 = UIView()
    pad10.translatesAutoresizingMaskIntoConstraints = false
    stackView6.addArrangedSubview(pad10)
    NSLayoutConstraint.activate([pad10.leadingAnchor.constraint(equalTo: stackView6.leadingAnchor), pad10.trailingAnchor.constraint(equalTo: stackView6.trailingAnchor)])
    let track11 = UIView()
    track11.translatesAutoresizingMaskIntoConstraints = false
    track11.backgroundColor = UIColor(red: 221 / 255.0, green: 226 / 255.0, blue: 236 / 255.0, alpha: 1.000)
    track11.layer.cornerRadius = 2.0
    track11.clipsToBounds = true
    pad10.addSubview(track11)
    track11.heightAnchor.constraint(equalToConstant: 4.0).isActive = true
    let fill12 = UIView()
    fill12.translatesAutoresizingMaskIntoConstraints = false
    fill12.backgroundColor = UIColor(red: 66 / 255.0, green: 94 / 255.0, blue: 145 / 255.0, alpha: 1.000)
    fill12.layer.cornerRadius = 2.0
    track11.addSubview(fill12)
    let wConstraint = fill12.widthAnchor.constraint(equalToConstant: 0)
    NSLayoutConstraint.activate([fill12.leadingAnchor.constraint(equalTo: track11.leadingAnchor), fill12.topAnchor.constraint(equalTo: track11.topAnchor), fill12.bottomAnchor.constraint(equalTo: track11.bottomAnchor), wConstraint])
    self.progressTrackView = track11
    self.progressFillView = fill12
    self.progressWidthConstraint = wConstraint
    NSLayoutConstraint.activate([track11.leadingAnchor.constraint(equalTo: pad10.leadingAnchor, constant: 24.0), track11.trailingAnchor.constraint(equalTo: pad10.trailingAnchor, constant: -24.0), track11.topAnchor.constraint(equalTo: pad10.topAnchor, constant: 22.0), track11.bottomAnchor.constraint(equalTo: pad10.bottomAnchor, constant: -22.0)])
    let sized13 = UIView()
    sized13.translatesAutoresizingMaskIntoConstraints = false
    stackView6.addArrangedSubview(sized13)
    sized13.heightAnchor.constraint(equalToConstant: 12.0).isActive = true
    let pad14 = UIView()
    pad14.translatesAutoresizingMaskIntoConstraints = false
    stackView6.addArrangedSubview(pad14)
    NSLayoutConstraint.activate([pad14.leadingAnchor.constraint(equalTo: stackView6.leadingAnchor), pad14.trailingAnchor.constraint(equalTo: stackView6.trailingAnchor)])
    let box15 = UIView()
    box15.translatesAutoresizingMaskIntoConstraints = false
    box15.backgroundColor = UIColor(red: 66 / 255.0, green: 94 / 255.0, blue: 145 / 255.0, alpha: 1.000)
    box15.layer.cornerRadius = 20.0
    box15.clipsToBounds = true
    pad14.addSubview(box15)
    let pad16 = UIView()
    pad16.translatesAutoresizingMaskIntoConstraints = false
    box15.addSubview(pad16)
    NSLayoutConstraint.activate([pad16.leadingAnchor.constraint(equalTo: box15.leadingAnchor), pad16.trailingAnchor.constraint(equalTo: box15.trailingAnchor), pad16.topAnchor.constraint(equalTo: box15.topAnchor), pad16.bottomAnchor.constraint(equalTo: box15.bottomAnchor)])
    let lbl17 = UILabel()
    lbl17.translatesAutoresizingMaskIntoConstraints = false
    lbl17.text = "Set Progress 50%"
    lbl17.textAlignment = .center
    lbl17.numberOfLines = 0
    lbl17.textColor = UIColor(red: 255 / 255.0, green: 255 / 255.0, blue: 255 / 255.0, alpha: 1.000)
    lbl17.font = .systemFont(ofSize: 14.0, weight: .medium)
    do {
      let ps = NSMutableParagraphStyle()
      ps.minimumLineHeight = (14.0 * 1.4285714285714286)
      ps.maximumLineHeight = (14.0 * 1.4285714285714286)
      ps.alignment = .center
      lbl17.attributedText = NSAttributedString(string: "Set Progress 50%", attributes: [.font: lbl17.font as Any, .foregroundColor: lbl17.textColor as Any, .paragraphStyle: ps, .kern: 0.0, .baselineOffset: ((14.0 * 1.4285714285714286) - lbl17.font.lineHeight) / 4])
    }
    lbl17.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
    pad16.addSubview(lbl17)
    NSLayoutConstraint.activate([lbl17.centerXAnchor.constraint(equalTo: pad16.centerXAnchor), lbl17.centerYAnchor.constraint(equalTo: pad16.centerYAnchor)])
    NSLayoutConstraint.activate([box15.leadingAnchor.constraint(equalTo: pad14.leadingAnchor, constant: 0.0), box15.trailingAnchor.constraint(equalTo: pad14.trailingAnchor, constant: -0.0), box15.topAnchor.constraint(equalTo: pad14.topAnchor, constant: 4.0), box15.bottomAnchor.constraint(equalTo: pad14.bottomAnchor, constant: -4.0)])
    let sized18 = UIView()
    sized18.translatesAutoresizingMaskIntoConstraints = false
    stackView6.addArrangedSubview(sized18)
    sized18.heightAnchor.constraint(equalToConstant: 8.0).isActive = true
    let pad19 = UIView()
    pad19.translatesAutoresizingMaskIntoConstraints = false
    stackView6.addArrangedSubview(pad19)
    NSLayoutConstraint.activate([pad19.leadingAnchor.constraint(equalTo: stackView6.leadingAnchor), pad19.trailingAnchor.constraint(equalTo: stackView6.trailingAnchor)])
    let box20 = UIView()
    box20.translatesAutoresizingMaskIntoConstraints = false
    box20.layer.cornerRadius = 20.0
    box20.clipsToBounds = true
    box20.layer.borderWidth = 1.0
    box20.layer.borderColor = UIColor(red: 116 / 255.0, green: 119 / 255.0, blue: 127 / 255.0, alpha: 1.000).cgColor
    pad19.addSubview(box20)
    let pad21 = UIView()
    pad21.translatesAutoresizingMaskIntoConstraints = false
    box20.addSubview(pad21)
    NSLayoutConstraint.activate([pad21.leadingAnchor.constraint(equalTo: box20.leadingAnchor), pad21.trailingAnchor.constraint(equalTo: box20.trailingAnchor), pad21.topAnchor.constraint(equalTo: box20.topAnchor), pad21.bottomAnchor.constraint(equalTo: box20.bottomAnchor)])
    let lbl22 = UILabel()
    lbl22.translatesAutoresizingMaskIntoConstraints = false
    lbl22.text = "Hide Native Splash"
    lbl22.textAlignment = .center
    lbl22.numberOfLines = 0
    lbl22.textColor = UIColor(red: 66 / 255.0, green: 94 / 255.0, blue: 145 / 255.0, alpha: 1.000)
    lbl22.font = .systemFont(ofSize: 14.0, weight: .medium)
    do {
      let ps = NSMutableParagraphStyle()
      ps.minimumLineHeight = (14.0 * 1.4285714285714286)
      ps.maximumLineHeight = (14.0 * 1.4285714285714286)
      ps.alignment = .center
      lbl22.attributedText = NSAttributedString(string: "Hide Native Splash", attributes: [.font: lbl22.font as Any, .foregroundColor: lbl22.textColor as Any, .paragraphStyle: ps, .kern: 0.0, .baselineOffset: ((14.0 * 1.4285714285714286) - lbl22.font.lineHeight) / 4])
    }
    lbl22.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
    pad21.addSubview(lbl22)
    NSLayoutConstraint.activate([lbl22.centerXAnchor.constraint(equalTo: pad21.centerXAnchor), lbl22.centerYAnchor.constraint(equalTo: pad21.centerYAnchor)])
    NSLayoutConstraint.activate([box20.leadingAnchor.constraint(equalTo: pad19.leadingAnchor, constant: 0.0), box20.trailingAnchor.constraint(equalTo: pad19.trailingAnchor, constant: -0.0), box20.topAnchor.constraint(equalTo: pad19.topAnchor, constant: 4.0), box20.bottomAnchor.constraint(equalTo: pad19.bottomAnchor, constant: -4.0)])
    let sized23 = UIView()
    sized23.translatesAutoresizingMaskIntoConstraints = false
    stackView6.addArrangedSubview(sized23)
    sized23.heightAnchor.constraint(equalToConstant: 24.0).isActive = true
    let lbl24 = UILabel()
    lbl24.translatesAutoresizingMaskIntoConstraints = false
    lbl24.text = "Native splash completed after first frame."
    lbl24.textAlignment = .center
    lbl24.numberOfLines = 0
    lbl24.textColor = UIColor(red: 29 / 255.0, green: 27 / 255.0, blue: 32 / 255.0, alpha: 1.000)
    lbl24.font = .systemFont(ofSize: 12.0, weight: .regular)
    do {
      let ps = NSMutableParagraphStyle()
      ps.minimumLineHeight = (12.0 * 1.3333333333333333)
      ps.maximumLineHeight = (12.0 * 1.3333333333333333)
      ps.alignment = .center
      lbl24.attributedText = NSAttributedString(string: "Native splash completed after first frame.", attributes: [.font: lbl24.font as Any, .foregroundColor: lbl24.textColor as Any, .paragraphStyle: ps, .kern: 0.4, .baselineOffset: ((12.0 * 1.3333333333333333) - lbl24.font.lineHeight) / 4])
    }
    lbl24.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
    stackView6.addArrangedSubview(lbl24)
    NSLayoutConstraint.activate([stackView6.leadingAnchor.constraint(equalTo: pad5.leadingAnchor, constant: 24.0), stackView6.trailingAnchor.constraint(equalTo: pad5.trailingAnchor, constant: -24.0), stackView6.topAnchor.constraint(equalTo: pad5.topAnchor, constant: 24.0), stackView6.bottomAnchor.constraint(equalTo: pad5.bottomAnchor, constant: -24.0)])
  }

  private func setupUI_basic_2() {
    view.backgroundColor = UIColor(red: 250 / 255.0, green: 248 / 255.0, blue: 255 / 255.0, alpha: 1.000)
    let box0 = UIView()
    box0.translatesAutoresizingMaskIntoConstraints = false
    box0.backgroundColor = UIColor(red: 250 / 255.0, green: 248 / 255.0, blue: 255 / 255.0, alpha: 1.000)
    view.addSubview(box0)
    let sized1 = UIView()
    sized1.translatesAutoresizingMaskIntoConstraints = false
    box0.addSubview(sized1)
    NSLayoutConstraint.activate([sized1.leadingAnchor.constraint(equalTo: box0.leadingAnchor), sized1.trailingAnchor.constraint(equalTo: box0.trailingAnchor), sized1.topAnchor.constraint(equalTo: box0.topAnchor), sized1.bottomAnchor.constraint(equalTo: box0.bottomAnchor)])
  }

  private func setupChannel() {
    guard let messenger = flutterViewController?.binaryMessenger else { return }
    channel = FlutterMethodChannel(
      name: "com.example.example/splash",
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
      percentLabel?.text = "\(pct)%"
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
    percentLabel?.text = "\(Int(nativeMax * 100))%"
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
fileprivate let splashScaleW: CGFloat = 1
fileprivate let splashScaleH: CGFloat = 1
fileprivate let splashScaleM: CGFloat = 1

// END flutter_custom_native_splash
