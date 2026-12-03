#!/usr/bin/env bash
set -euo pipefail

PROJECT_ROOT="${1:?Usage: render_ios_preview.sh <project_root> <flavor> <out_dir>}"
FLAVOR="${2:-default}"
OUT_DIR="${3:?Usage: render_ios_preview.sh <project_root> <flavor> <out_dir>}"
mkdir -p "$OUT_DIR"

WORK_DIR="/tmp/splash_ios_preview_build"
rm -rf "$WORK_DIR"
mkdir -p "$WORK_DIR/PreviewApp.app"

IOS_RUNNER="$PROJECT_ROOT/ios/Runner"
SB_NAME="LaunchScreen"
if [[ "$FLAVOR" != "default" && "$FLAVOR" != "general" && -f "$IOS_RUNNER/LaunchScreen-${FLAVOR}.storyboard" ]]; then
  SB_NAME="LaunchScreen-${FLAVOR}"
fi

# 1. Compile Assets.xcassets
xcrun actool "$IOS_RUNNER/Assets.xcassets" \
  --compile "$WORK_DIR/PreviewApp.app" \
  --platform iphonesimulator \
  --minimum-deployment-target 13.0 \
  --output-partial-info-plist "$WORK_DIR/assets_info.plist" >/dev/null

# 2. Compile Storyboard
if [[ "$SB_NAME" == "LaunchScreen" ]]; then
  SB_PATH="$IOS_RUNNER/Base.lproj/LaunchScreen.storyboard"
else
  SB_PATH="$IOS_RUNNER/${SB_NAME}.storyboard"
fi
xcrun ibtool --compile "$WORK_DIR/PreviewApp.app/${SB_NAME}.storyboardc" "$SB_PATH" >/dev/null

# 3. Extract SplashViewController from AppDelegate.swift with Flutter stubs + preview runner
python3 - "$IOS_RUNNER/AppDelegate.swift" "$FLAVOR" "$SB_NAME" "$WORK_DIR/main.swift" << 'PYEOF'
import re, sys
app_del_path, flavor, sb_name, out_swift = sys.argv[1:5]
src = open(app_del_path).read()
idx = src.find("class SplashViewController:")
if idx == -1:
    raise RuntimeError("SplashViewController not found in AppDelegate.swift")
splash_vc = src[idx:]
splash_vc = re.sub(r'\bprivate\s+', '', splash_vc)

# Override bundleIdentifier check if flavor is specified
if flavor not in ("", "default", "general"):
    splash_vc = splash_vc.replace(
        'Bundle.main.bundleIdentifier ?? ""',
        f'"{flavor}"',
    )

harness = f'''import UIKit

class FlutterEngine {{ let binaryMessenger: Any = NSObject() }}
class AppDelegate: UIResponder, UIApplicationDelegate {{ var flutterEngine: FlutterEngine? }}
class FlutterViewController: UIViewController {{
  init(engine: FlutterEngine, nibName: String?, bundle: Bundle?) {{ super.init(nibName: nibName, bundle: bundle) }}
  required init?(coder: NSCoder) {{ fatalError() }}
}}
class FlutterMethodCall {{ let method = ""; let arguments: Any? = nil }}
let FlutterMethodNotImplemented = NSObject()
class FlutterMethodChannel {{
  init(name: String, binaryMessenger: Any) {{}}
  func setMethodCallHandler(_ h: @escaping (FlutterMethodCall, @escaping (Any?) -> Void) -> Void) {{}}
  func invokeMethod(_ method: String, arguments: Any?) {{}}
}}
extension UIApplication {{}}

{splash_vc}

@main
class PreviewAppDelegate: UIResponder, UIApplicationDelegate {{
  func application(
    _ application: UIApplication,
    configurationForConnecting connectingSceneSession: UISceneSession,
    options: UIScene.ConnectionOptions
  ) -> UISceneConfiguration {{
    let cfg = UISceneConfiguration(name: "Default", sessionRole: connectingSceneSession.role)
    cfg.delegateClass = PreviewSceneDelegate.self
    return cfg
  }}
}}

class PreviewSceneDelegate: UIResponder, UIWindowSceneDelegate {{
  var window: UIWindow?
  func scene(
    _ scene: UIScene,
    willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions
  ) {{
    guard let ws = scene as? UIWindowScene else {{ return }}
    let win = UIWindow(windowScene: ws)
    self.window = win
    let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
    try? FileManager.default.createDirectory(at: docs, withIntermediateDirectories: true)

    // 1. Render Storyboard (0%)
    let sb = UIStoryboard(name: "{sb_name}", bundle: .main)
    if let sbVC = sb.instantiateInitialViewController() {{
      win.rootViewController = sbVC
      win.makeKeyAndVisible()
      sbVC.view.frame = win.bounds
      sbVC.view.setNeedsLayout()
      sbVC.view.layoutIfNeeded()
      RunLoop.current.run(until: Date(timeIntervalSinceNow: 0.2))
      let img = UIGraphicsImageRenderer(bounds: win.bounds).image {{ _ in
        win.drawHierarchy(in: win.bounds, afterScreenUpdates: true)
      }}
      try? img.pngData()?.write(to: docs.appendingPathComponent("ios_storyboard.png"))
    }}

    // 2. Render SplashViewController at 0%, 50%, 100%
    let vc = SplashViewController()
    win.rootViewController = vc
    win.makeKeyAndVisible()
    vc.view.frame = win.bounds
    vc.view.setNeedsLayout()
    vc.view.layoutIfNeeded()
    vc.displayLink?.invalidate()
    vc.displayLink = nil

    for pct in [0, 50, 100] {{
      let frac = CGFloat(pct) / 100.0
      vc.currentProgress = frac
      vc.percentLabel?.text = "\\(pct)%"
      if let track = vc.progressTrackView, let wc = vc.progressWidthConstraint {{
        wc.constant = track.bounds.width * frac
      }}
      vc.view.setNeedsLayout()
      vc.view.layoutIfNeeded()
      RunLoop.current.run(until: Date(timeIntervalSinceNow: 0.15))
      let img = UIGraphicsImageRenderer(bounds: win.bounds).image {{ _ in
        win.drawHierarchy(in: win.bounds, afterScreenUpdates: true)
      }}
      try? img.pngData()?.write(to: docs.appendingPathComponent("ios_native_\\(pct).png"))
    }}
    try? "DONE".write(to: docs.appendingPathComponent("_done.txt"), atomically: true, encoding: .utf8)
  }}
}}
'''
open(out_swift, "w").write(harness)
PYEOF

# 4. Write minimal Info.plist + compile binary
cat > "$WORK_DIR/PreviewApp.app/Info.plist" << 'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleExecutable</key><string>PreviewApp</string>
  <key>CFBundleIdentifier</key><string>com.splashpreview.app</string>
  <key>CFBundleName</key><string>PreviewApp</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>1.0</string>
  <key>CFBundleVersion</key><string>1</string>
  <key>UIApplicationSceneManifest</key>
  <dict>
    <key>UIApplicationSupportsMultipleScenes</key><false/>
  </dict>
</dict>
</plist>
PLIST

SDK_PATH=$(xcrun --sdk iphonesimulator --show-sdk-path)
ARCH=$(uname -m)
TARGET="${ARCH}-apple-ios15.0-simulator"
xcrun -sdk iphonesimulator swiftc \
  -target "$TARGET" \
  -sdk "$SDK_PATH" \
  -parse-as-library \
  -framework UIKit -framework QuartzCore \
  "$WORK_DIR/main.swift" \
  -o "$WORK_DIR/PreviewApp.app/PreviewApp"
codesign --force --sign - "$WORK_DIR/PreviewApp.app" >/dev/null 2>&1 || true

# 5. Install and launch on booted iOS Simulator, copy PNGs + build GIF
xcrun simctl install booted "$WORK_DIR/PreviewApp.app"
DATA_DIR=$(xcrun simctl get_app_container booted com.splashpreview.app data)
rm -f "$DATA_DIR/Documents/_done.txt"
xcrun simctl launch --terminate-running-process booted com.splashpreview.app >/dev/null

for _ in $(seq 1 40); do
  if [[ -f "$DATA_DIR/Documents/_done.txt" ]]; then break; fi
  sleep 0.2
done

cp "$DATA_DIR/Documents/ios_storyboard.png" "$OUT_DIR/ios_storyboard.png"
cp "$DATA_DIR/Documents/ios_native_0.png" "$OUT_DIR/ios_native_0.png"
cp "$DATA_DIR/Documents/ios_native_50.png" "$OUT_DIR/ios_native_50.png"
cp "$DATA_DIR/Documents/ios_native_100.png" "$OUT_DIR/ios_native_100.png"

python3 - "$OUT_DIR" << 'PYEOF'
import os, sys
from PIL import Image
out_dir = sys.argv[1]
frames = [
    Image.open(os.path.join(out_dir, f"ios_native_{p}.png")).convert("P", palette=Image.Palette.ADAPTIVE)
    for p in (0, 50, 100)
]
frames[0].save(
    os.path.join(out_dir, "ios_native.gif"),
    save_all=True,
    append_images=frames[1:],
    duration=700,
    loop=0,
)
print(f"Rendered iOS previews in {out_dir}")
PYEOF
