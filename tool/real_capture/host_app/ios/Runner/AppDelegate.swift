import Flutter
import UIKit

@main
@objc class AppDelegate: UIResponder, UIApplicationDelegate {
  func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return true
  }

  func application(
    _ application: UIApplication,
    configurationForConnecting connectingSceneSession: UISceneSession,
    options: UIScene.ConnectionOptions
  ) -> UISceneConfiguration {
    let cfg = UISceneConfiguration(
      name: "Default",
      sessionRole: connectingSceneSession.role
    )
    cfg.delegateClass = HostSceneDelegate.self
    return cfg
  }
}

class HostSceneDelegate: UIResponder, UIWindowSceneDelegate {
  var window: UIWindow?

  func scene(
    _ scene: UIScene,
    willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions
  ) {
    guard let ws = scene as? UIWindowScene else { return }
    let win = UIWindow(windowScene: ws)
    let fvc = FlutterViewController()
    if UserDefaults.standard.object(forKey: "splashPreviewPercent") != nil {
      win.rootViewController = SplashViewController(flutterViewController: fvc)
    } else {
      win.rootViewController = fvc
    }
    self.window = win
    win.makeKeyAndVisible()
  }
}
