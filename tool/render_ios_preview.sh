#!/usr/bin/env bash
set -euo pipefail

PROJECT_ROOT=""
FLAVOR="default"
OUT_DIR=""
WIDTH_PX="0"
HEIGHT_PX="0"
SCALE="0"
THEME="light"
STATUS_BAR="none"
PERCENTS=""

POS=()
for arg in "$@"; do
  case "$arg" in
    --width-px=*) WIDTH_PX="${arg#*=}" ;;
    --height-px=*) HEIGHT_PX="${arg#*=}" ;;
    --scale=*) SCALE="${arg#*=}" ;;
    --theme=*) THEME="${arg#*=}" ;;
    --status-bar=*) STATUS_BAR="${arg#*=}" ;;
    --percents=*) PERCENTS="${arg#*=}" ;;
    *) POS+=("$arg") ;;
  esac
done

PROJECT_ROOT="${POS[0]:?Usage: render_ios_preview.sh <project_root> <flavor> <out_dir> [--width-px=...] [--height-px=...] [--scale=...] [--theme=light|dark] [--status-bar=demo|none] [--percents=...]}"
FLAVOR="${POS[1]:-default}"
OUT_DIR="${POS[2]:?Usage: render_ios_preview.sh <project_root> <flavor> <out_dir>}"
mkdir -p "$OUT_DIR"

WORK_DIR="/tmp/splash_ios_preview_build"
rm -rf "$WORK_DIR"
mkdir -p "$WORK_DIR/PreviewApp.app"

IOS_RUNNER="$PROJECT_ROOT/ios/Runner"
SB_NAME="LaunchScreen"
if [[ "$FLAVOR" != "default" && "$FLAVOR" != "general" && -f "$IOS_RUNNER/LaunchScreen-${FLAVOR}.storyboard" ]]; then
  SB_NAME="LaunchScreen-${FLAVOR}"
fi

# 1. Copy Assets.xcassets to temp dir and rasterize any SVG imagesets to 2x PNG for Storyboard
ASSETS_TMP="$WORK_DIR/Assets.xcassets"
cp -R "$IOS_RUNNER/Assets.xcassets" "$ASSETS_TMP"
python3 - "$ASSETS_TMP" << 'PYEOF'
import json, os, re, sys, xml.etree.ElementTree as ET
from PIL import Image, ImageDraw

assets_dir = sys.argv[1]
def parse_d(d):
    toks = re.findall(r"[MLHVCZmlhvcz]|-?[0-9]*\.?[0-9]+", d)
    subs, cur, cx, cy, sx, sy, i, cmd = [], [], 0.0, 0.0, 0.0, 0.0, 0, ""
    def num():
        nonlocal i
        v = float(toks[i]); i += 1; return v
    while i < len(toks):
        if toks[i].isalpha():
            cmd = toks[i]; i += 1
            if cmd in ("Z", "z"):
                if cur: cur.append((sx, sy)); subs.append(cur); cur = []
                cx, cy = sx, sy
            continue
        if cmd in ("M", "m"):
            if cur: subs.append(cur)
            nx, ny = num(), num()
            if cmd == "m": nx += cx; ny += cy
            cx, cy, sx, sy = nx, ny, nx, ny
            cur = [(cx, cy)]
            cmd = "L" if cmd == "M" else "l"
        elif cmd in ("L", "l"):
            nx, ny = num(), num()
            if cmd == "l": nx += cx; ny += cy
            cx, cy = nx, ny; cur.append((cx, cy))
        elif cmd in ("H", "h"):
            cx = num() + (cx if cmd == "h" else 0); cur.append((cx, cy))
        elif cmd in ("V", "v"):
            cy = num() + (cy if cmd == "v" else 0); cur.append((cx, cy))
        elif cmd in ("C", "c"):
            x1, y1, x2, y2, x3, y3 = num(), num(), num(), num(), num(), num()
            if cmd == "c": x1 += cx; y1 += cy; x2 += cx; y2 += cy; x3 += cx; y3 += cy
            p0 = (cx, cy)
            for s_i in range(1, 17):
                t = s_i / 16.0; mt = 1.0 - t
                cur.append((
                    mt**3*p0[0] + 3*mt**2*t*x1 + 3*mt*t**2*x2 + t**3*x3,
                    mt**3*p0[1] + 3*mt**2*t*y1 + 3*mt*t**2*y2 + t**3*y3,
                ))
            cx, cy = x3, y3
        else:
            i += 1
    if cur: subs.append(cur)
    return subs

for root_d, _, files in os.walk(assets_dir):
    if not root_d.endswith(".imageset"):
        continue
    svgs = [f for f in files if f.endswith(".svg")]
    pngs = [f for f in files if f.endswith(".png")]
    if svgs and not pngs:
        svg_p = os.path.join(root_d, svgs[0])
        base = os.path.splitext(svgs[0])[0]
        try:
            sroot = ET.parse(svg_p).getroot()
            vb = sroot.attrib.get("viewBox", "0 0 24 24").split()
            vw, vh = float(vb[2]), float(vb[3])
            tw, th = int(vw * 2), int(vh * 2)
            im = Image.new("RGBA", (tw, th), (0, 0, 0, 0))
            sd = ImageDraw.Draw(im)
            for pel in sroot.iter():
                if pel.tag.endswith("path") and pel.attrib.get("d"):
                    fill_s = (pel.attrib.get("fill") or "").strip()
                    fill_c = None
                    if fill_s.startswith("#") and len(fill_s) in (7, 9):
                        h = fill_s[1:]
                        if len(h) == 6:
                            fill_c = (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16), 255)
                        else:
                            fill_c = (int(h[2:4], 16), int(h[4:6], 16), int(h[6:8], 16), int(h[0:2], 16))
                    sw = max(1, int(round(float(pel.attrib.get("stroke-width", "1.5")) * 2)))
                    for sp in parse_d(pel.attrib["d"]):
                        pts = [(px * 2, py * 2) for px, py in sp]
                        if fill_c and fill_c[3] > 0 and len(pts) >= 3:
                            sd.polygon(pts, fill=fill_c)
                        elif len(pts) >= 2:
                            sd.line(pts, fill=(0, 0, 0, 255), width=sw, joint="curve")
            png_name = f"{base}@2x.png"
            im.save(os.path.join(root_d, png_name))
            os.remove(svg_p)
            cj = os.path.join(root_d, "Contents.json")
            with open(cj, "w") as f:
                json.dump({
                    "images": [{"filename": png_name, "idiom": "universal", "scale": "2x"}],
                    "info": {"author": "xcode", "version": 1}
                }, f, indent=2)
        except Exception:
            pass
PYEOF

xcrun actool "$ASSETS_TMP" \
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
python3 - "$IOS_RUNNER/AppDelegate.swift" "$FLAVOR" "$SB_NAME" "$WORK_DIR/main.swift" "$WIDTH_PX" "$HEIGHT_PX" "$SCALE" "$THEME" "$STATUS_BAR" "$PERCENTS" << 'PYEOF'
import re, sys
app_del_path, flavor, sb_name, out_swift, width_px_s, height_px_s, scale_s, theme_s, status_bar_s, percents_s = sys.argv[1:11]
width_px = int(width_px_s or 0)
height_px = int(height_px_s or 0)
scale_f = float(scale_s or 0)
pct_list = [int(x) for x in percents_s.split(",") if x] if percents_s else list(range(0, 101, 5))
pct_swift = ", ".join(str(x) for x in pct_list)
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
  var binaryMessenger: Any = NSObject()
  init(engine: FlutterEngine, nibName: String?, bundle: Bundle?) {{ super.init(nibName: nibName, bundle: bundle) }}
  init() {{ super.init(nibName: nil, bundle: nil) }}
  required init?(coder: NSCoder) {{ fatalError() }}
  func setFlutterViewDidRenderCallback(_ cb: @escaping () -> Void) {{}}
}}
enum SplashOverlay {{ static func finish() {{}} }}
class FlutterMethodCall {{ let method = ""; let arguments: Any? = nil }}
let FlutterMethodNotImplemented = NSObject()
class FlutterMethodChannel {{
  init(name: String, binaryMessenger: Any) {{}}
  func setMethodCallHandler(_ h: ((FlutterMethodCall, @escaping (Any?) -> Void) -> Void)?) {{}}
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
    if {width_px} > 0 && {height_px} > 0 && {scale_f} > 0 {{
      win.frame = CGRect(x: 0, y: 0, width: CGFloat({width_px}) / CGFloat({scale_f}), height: CGFloat({height_px}) / CGFloat({scale_f}))
    }}
    if "{theme_s}" == "dark" {{
      win.overrideUserInterfaceStyle = .dark
    }}
    self.window = win
    let srgbFmt = UIGraphicsImageRendererFormat.preferred()
    srgbFmt.preferredRange = .standard
    if {scale_f} > 0 {{
      srgbFmt.scale = CGFloat({scale_f})
    }}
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
      let img = UIGraphicsImageRenderer(bounds: win.bounds, format: srgbFmt).image {{ _ in
        win.drawHierarchy(in: win.bounds, afterScreenUpdates: true)
      }}
      try? img.pngData()?.write(to: docs.appendingPathComponent("ios_storyboard.png"))
    }}

    // 2. Render SplashViewController at 0%, 50%, 100%
    let vc = SplashViewController(flutterViewController: FlutterViewController())
    win.rootViewController = vc
    win.makeKeyAndVisible()
    vc.view.frame = win.bounds
    vc.view.setNeedsLayout()
    vc.view.layoutIfNeeded()
    vc.displayLink?.invalidate()
    vc.displayLink = nil

    for pct in [{pct_swift}] {{
      let clamped = min(max(0, min(100, pct)), Int(vc.nativeMax * 100))
      let frac = CGFloat(clamped) / 100.0
      vc.currentProgress = frac
      vc.percentLabel?.text = "\\(clamped)%"
      if let track = vc.progressTrackView, let wc = vc.progressWidthConstraint {{
        wc.constant = track.bounds.width * frac
      }}
      vc.progressFillView?.isHidden = (clamped == 0)
      vc.view.setNeedsLayout()
      vc.view.layoutIfNeeded()
      RunLoop.current.run(until: Date(timeIntervalSinceNow: 0.05))
      let img = UIGraphicsImageRenderer(bounds: win.bounds, format: srgbFmt).image {{ ctx in
        win.drawHierarchy(in: win.bounds, afterScreenUpdates: true)
        if "{status_bar_s}" == "demo" {{
          let fg: UIColor = ("{theme_s}" == "dark") ? .white : .black
          let attrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 17, weight: .semibold),
            .foregroundColor: fg,
          ]
          NSAttributedString(string: "9:41", attributes: attrs).draw(at: CGPoint(x: 56, y: 21))
          let symCfg = UIImage.SymbolConfiguration(pointSize: 13, weight: .semibold)
          if let cell = UIImage(systemName: "cellularbars", withConfiguration: symCfg)?.withTintColor(fg, renderingMode: .alwaysOriginal) {{
            cell.draw(at: CGPoint(x: win.bounds.width - 114, y: 24))
          }}
          if let wifi = UIImage(systemName: "wifi", withConfiguration: symCfg)?.withTintColor(fg, renderingMode: .alwaysOriginal) {{
            wifi.draw(at: CGPoint(x: win.bounds.width - 89, y: 24))
          }}
          fg.setFill()
          UIBezierPath(roundedRect: CGRect(x: win.bounds.width - 62, y: 26, width: 24, height: 11), cornerRadius: 3).fill()
        }}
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
/usr/libexec/PlistBuddy -c "Add :UILaunchStoryboardName string $SB_NAME" "$WORK_DIR/PreviewApp.app/Info.plist"

SDK_PATH=$(xcrun --sdk iphonesimulator --show-sdk-path)
ARCH=$(uname -m)
TARGET="${ARCH}-apple-ios15.0-simulator"
xcrun -sdk iphonesimulator swiftc \
  -target "$TARGET" \
  -sdk "$SDK_PATH" \
  -parse-as-library \
  -framework UIKit -framework QuartzCore -framework CoreImage \
  "$WORK_DIR/main.swift" \
  -o "$WORK_DIR/PreviewApp.app/PreviewApp"
codesign --force --sign - "$WORK_DIR/PreviewApp.app" >/dev/null 2>&1 || true

# 5. Install and launch on booted iOS Simulator, copy PNGs + build GIF
if ! xcrun simctl list devices booted | grep -q "(Booted)"; then
  SIM_ID=$(xcrun simctl list devices available | grep -m1 "iPhone 16 Pro (" | sed -E 's/.*\(([0-9A-F-]{36})\).*/\1/')
  xcrun simctl boot "$SIM_ID"
  xcrun simctl bootstatus "$SIM_ID" >/dev/null
fi
if [[ "$THEME" == "dark" ]]; then
  xcrun simctl ui booted appearance dark >/dev/null 2>&1 || true
else
  xcrun simctl ui booted appearance light >/dev/null 2>&1 || true
fi
xcrun simctl install booted "$WORK_DIR/PreviewApp.app"
DATA_DIR=$(xcrun simctl get_app_container booted com.splashpreview.app data)
rm -f "$DATA_DIR/Documents/_done.txt"
xcrun simctl launch --terminate-running-process booted com.splashpreview.app >/dev/null

for _ in $(seq 1 40); do
  if [[ -f "$DATA_DIR/Documents/_done.txt" ]]; then break; fi
  sleep 0.2
done

cp "$DATA_DIR/Documents/ios_storyboard.png" "$OUT_DIR/ios_storyboard.png"
if [[ -n "$PERCENTS" ]]; then
  IFS=',' read -ra PCT_ARR <<< "$PERCENTS"
  for p in "${PCT_ARR[@]}"; do
    cp "$DATA_DIR/Documents/ios_native_${p}.png" "$OUT_DIR/ios_native_${p}.png"
  done
else
  for p in $(seq 0 5 100); do
    cp "$DATA_DIR/Documents/ios_native_${p}.png" "$OUT_DIR/ios_native_${p}.png"
  done
fi
echo "Rendered iOS previews in $OUT_DIR"
