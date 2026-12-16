// Embedded Python sources keep their natural line length.
// ignore_for_file: lines_longer_than_80_chars
import 'dart:io';
import 'dart:isolate';

import 'package:flutter_custom_native_splash/src/dart_splash_parser.dart';
import 'package:flutter_custom_native_splash/src/real_capture/device_capture.dart';
import 'package:flutter_custom_native_splash/src/splash_ir.dart';
import 'package:flutter_custom_native_splash/src/yaml_config.dart';
import 'package:path/path.dart' as p;

/// Renders Flutter / Android / iOS splash screenshots (0%..100% + animated
/// flows) side by side and pixel-compares them.
abstract final class ScreenshotRenderer {
  /// Root folder of this package (holds the `tool/` render scripts).
  static String packageRoot() {
    if (File(p.join(Directory.current.path, 'tool/render_android_preview.py'))
        .existsSync()) {
      return Directory.current.path;
    }
    final uri = Isolate.resolvePackageUriSync(
      Uri.parse('package:flutter_custom_native_splash/generator.dart'),
    );
    if (uri != null) {
      return p.dirname(p.dirname(uri.toFilePath()));
    }
    throw StateError('Cannot locate package flutter_custom_native_splash');
  }

  /// Renders screenshots of [projectRoot] into `outputDir/<project>/<flavor>`.
  ///
  /// [flavor] renders one flavor; `null` or `all` renders every flavor.
  /// Returns a non-zero code when a render or pixel check fails.
  static Future<int> run({
    required String projectRoot,
    required String outputDir,
    String? flavor,
    DeviceInfo? device,
    String theme = 'light',
    String statusBar = 'none',
  }) async {
    final pkgRoot = packageRoot();
    final yaml = YamlSplashConfig.loadFromProject(projectRoot);
    final flavors = (flavor != null && flavor != 'all')
        ? [flavor]
        : (yaml.flavorConfigs.isNotEmpty
            ? yaml.flavorConfigs.keys.toList()
            : [yaml.flavor ?? 'default']);
    final projectName = _resolveProjectName(projectRoot);
    var code = 0;
    final extraArgs = _rendererArgs(
      device: device,
      theme: theme,
      statusBar: statusBar,
    );

    for (final name in flavors) {
      final outDir = p.join(outputDir, projectName, name);
      Directory(outDir).createSync(recursive: true);
      stdout.writeln(
        'Rendering screenshots for project=$projectName flavor=$name '
        'into $outDir ...',
      );

      if (Platform.isMacOS) {
        final iosRes = Process.runSync(
          'bash',
          [
            p.join(pkgRoot, 'tool', 'render_ios_preview.sh'),
            projectRoot,
            name,
            outDir,
            ...extraArgs,
          ],
          environment: _pythonEnv(pkgRoot),
        );
        stdout.write(iosRes.stdout);
        if (iosRes.exitCode != 0) {
          stderr.writeln('iOS screenshot error ($name):\n${iosRes.stderr}');
          code = iosRes.exitCode;
        }
      } else {
        stdout.writeln('Skipping iOS screenshots (requires macOS + Xcode).');
      }

      final androidRes = Process.runSync(
        _pythonExecutable(pkgRoot),
        [
          p.join(pkgRoot, 'tool', 'render_android_preview.py'),
          projectRoot,
          name,
          outDir,
          ...extraArgs,
        ],
      );
      stdout.write(androidRes.stdout);
      if (androidRes.exitCode != 0) {
        stderr.writeln(
          'Android screenshot error ($name):\n${androidRes.stderr}',
        );
        code = androidRes.exitCode;
      }

      final fCfg = yaml.flavorConfigs[name] ?? yaml;
      final ir = DartSplashParser.parseFile(
        projectRoot: projectRoot,
        filePath: fCfg.flutterSplashPath!,
        flavor: fCfg.flavor ?? name,
        percentParam: fCfg.percentParam,
        deviceDp: device == null
            ? null
            : (
                width: device.widthPx / device.scale,
                height: device.heightPx / device.scale,
              ),
      );
      _renderFlutterIrPreview(pkgRoot, projectRoot, ir, outDir, device: device);
      final organized = _organizePerPlatformOutputs(outDir, projectName, name);
      if (organized != 0) code = organized;
      stdout.writeln('All screenshots ready in $outDir');
    }
    return code;
  }

  /// Renders a single native platform preview (`android` or `ios`) into
  /// [outputDir] using optional [device] geometry, [theme], [statusBar], and
  /// [percents].
  static Future<void> runNativePreview({
    required String projectRoot,
    required String outputDir,
    required String platform,
    String flavor = 'default',
    DeviceInfo? device,
    String theme = 'light',
    String statusBar = 'none',
    List<int>? percents,
  }) async {
    final pkgRoot = packageRoot();
    Directory(outputDir).createSync(recursive: true);
    final extraArgs = _rendererArgs(
      device: device,
      theme: theme,
      statusBar: statusBar,
      percents: percents,
    );
    if (platform == 'android') {
      final res = Process.runSync(
        _pythonExecutable(pkgRoot),
        [
          p.join(pkgRoot, 'tool', 'render_android_preview.py'),
          projectRoot,
          flavor,
          outputDir,
          ...extraArgs,
        ],
      );
      if (res.exitCode != 0) {
        throw ProcessException(
          'render_android_preview.py',
          extraArgs,
          res.stderr.toString(),
          res.exitCode,
        );
      }
    } else if (platform == 'ios') {
      final res = Process.runSync(
        'bash',
        [
          p.join(pkgRoot, 'tool', 'render_ios_preview.sh'),
          projectRoot,
          flavor,
          outputDir,
          ...extraArgs,
        ],
        environment: _pythonEnv(pkgRoot),
      );
      if (res.exitCode != 0) {
        throw ProcessException(
          'render_ios_preview.sh',
          extraArgs,
          res.stderr.toString(),
          res.exitCode,
        );
      }
    } else {
      throw ArgumentError.value(
          platform, 'platform', 'Expected android or ios',);
    }
  }

  /// Renders only the simulated Flutter reference previews into [outputDir].
  static void renderFlutterPreview({
    required String projectRoot,
    required SplashScreenIr ir,
    required String outputDir,
    DeviceInfo? device,
  }) {
    Directory(outputDir).createSync(recursive: true);
    _renderFlutterIrPreview(
      packageRoot(),
      projectRoot,
      ir,
      outputDir,
      device: device,
    );
  }

  static List<String> _rendererArgs({
    DeviceInfo? device,
    String theme = 'light',
    String statusBar = 'none',
    List<int>? percents,
  }) =>
      [
        if (device != null) ...[
          '--width-px=${device.widthPx}',
          '--height-px=${device.heightPx}',
          '--scale=${device.scale}',
          if (device.statusBarPx != null) '--status-px=${device.statusBarPx}',
          if (device.navBarPx != null) '--nav-px=${device.navBarPx}',
          if (device.fontScale != null) '--font-scale=${device.fontScale}',
        ],
        '--theme=$theme',
        '--status-bar=$statusBar',
        if (percents != null && percents.isNotEmpty)
          '--percents=${percents.join(',')}',
      ];

  static String _pythonExecutable(String pkgRoot) {
    final venvPy = File(
      Platform.isWindows
          ? p.join(pkgRoot, '.venv', 'Scripts', 'python.exe')
          : p.join(pkgRoot, '.venv', 'bin', 'python3'),
    );
    if (venvPy.existsSync()) return venvPy.path;
    return Platform.isWindows ? 'python' : 'python3';
  }

  static Map<String, String>? _pythonEnv(String pkgRoot) {
    final venvBin = p.join(pkgRoot, '.venv', 'bin');
    if (!Directory(venvBin).existsSync()) return null;
    final curPath = Platform.environment['PATH'] ?? '';
    return {...Platform.environment, 'PATH': '$venvBin:$curPath'};
  }
}

String _resolveProjectName(String projectRoot) {
  final pubspec = File(p.join(projectRoot, 'pubspec.yaml'));
  if (pubspec.existsSync()) {
    for (final line in pubspec.readAsLinesSync()) {
      final match =
          RegExp(r'^name:\s*([A-Za-z0-9_\-]+)').firstMatch(line.trim());
      if (match != null) {
        return match.group(1)!;
      }
    }
  }
  return p.basename(p.normalize(projectRoot));
}

void _renderFlutterIrPreview(
  String pkgRoot,
  String projectRoot,
  SplashScreenIr ir,
  String outDir, {
  DeviceInfo? device,
}) {
  final specPath = p.join(outDir, '_flutter_ir.json');
  File(specPath).writeAsStringSync(_encodeIrJson(ir.root, projectRoot));
  const pyScript = r'''
import json, os, sys
from PIL import Image, ImageDraw, ImageFont, ImageFilter

spec = json.load(open(sys.argv[1]))
project_root = sys.argv[2]
out_dir = sys.argv[3]
PLAT = sys.argv[4]
PKG = sys.argv[5]
W, H, S = (402, 874, 3) if PLAT == "ios" else (393, 852, 2)
SAFE_T, SAFE_B = (62, 34) if PLAT == "ios" else (44, 34)
FONT_SCALE = 1.0
if PLAT == "android" and len(sys.argv) > 6 and sys.argv[6]:
    _wpx, _hpx, _sc = sys.argv[6].split(",")
    S = float(_sc)
    W, H = int(_wpx) / S, int(_hpx) / S
    if len(sys.argv) > 7 and sys.argv[7]:
        SAFE_T = int(sys.argv[7]) / S
    if len(sys.argv) > 8 and sys.argv[8]:
        SAFE_B = int(sys.argv[8]) / S
    if len(sys.argv) > 9 and sys.argv[9]:
        FONT_SCALE = float(sys.argv[9])

def _scale_fonts(n):
    if isinstance(n, dict):
        if n.get("k") in ("text", "pct") and "fs" in n: n["fs"] = _ar.sp_to_dp(n["fs"], FONT_SCALE)
        for v in n.values(): _scale_fonts(v)
    elif isinstance(n, list):
        for v in n: _scale_fonts(v)

if FONT_SCALE != 1.0:
    sys.path.insert(0, os.path.join(PKG, "tool"))
    import render_android_preview as _ar
    _scale_fonts(spec)

def _pubspec_fonts():
    fams, cur, w = {}, None, None
    try: lines = open(os.path.join(project_root, "pubspec.yaml")).read().splitlines()
    except OSError: return fams
    import re
    for ln in lines:
        m = re.match(r"^\s*-\s*family:\s*(.+?)\s*$", ln)
        if m: cur = m.group(1).strip("'\""); fams.setdefault(cur, []); continue
        m = re.match(r"^\s*-\s*asset:\s*(\S+)", ln)
        if m and cur is not None: fams[cur].append([m.group(1), 400]); continue
        m = re.match(r"^\s*weight:\s*(\d+)", ln)
        if m and cur and fams[cur]: fams[cur][-1][1] = int(m.group(1))
    return fams

FONTS = _pubspec_fonts()

sys.path.insert(0, os.path.join(PKG, "tool"))
import render_android_preview as _ar

def font_file(weight=400, family=None):
    files = FONTS.get(family) if family else None
    if files:
        asset, _ = min(files, key=lambda a: abs(a[1] - weight))
        fp = os.path.join(project_root, asset)
        if os.path.exists(fp): return fp
    return None

import ttf_advance as _ta

def glyph_run(fp, size_px, text, ls_px=0.0):
    upm, adv, cmap, subs = _ta.load(fp)
    xs, x, prev = [], 0.0, None
    for ch in text:
        g = cmap.get(ord(ch), 0)
        if prev is not None: x += _ta.kern(subs, prev, g) * size_px / upm
        xs.append(x)
        x += adv[min(g, len(adv) - 1)] * size_px / upm + ls_px
        prev = g
    return xs, x

def line_box(n, size_px):
    fp = font_file(n.get("fw", 400), n.get("ff"))
    if PLAT == "android":
        if fp is None: fp = os.path.join(PKG, "tool", "fonts", "Roboto.ttf")
        _, ascent, descent, _ = _ar.android_font_metrics(fp, size_px)
        natural = descent - ascent
        if n.get("lh"):
            lh_px = n["fs"] * n["lh"] * S
            return lh_px, (lh_px - natural) / 2 - ascent
        return natural, -ascent
    f = load_font(size_px, n.get("fw", 400), n.get("ff"))
    nat = sum(f.getmetrics())
    lh_px = n["fs"] * n["lh"] * S if n.get("lh") else nat
    return lh_px, (lh_px - nat) / 2 + f.getmetrics()[0]

def load_font(sz, weight=400, family=None):
    files = FONTS.get(family) if family else None
    if files:
        asset, _ = min(files, key=lambda a: abs(a[1] - weight))
        fp = os.path.join(project_root, asset)
        if os.path.exists(fp):
            try: return ImageFont.truetype(fp, max(8, int(sz)))
            except OSError: pass
    if PLAT != "android":
        try:
            f = ImageFont.truetype("/System/Library/Fonts/SFNS.ttf", max(8, int(sz)))
            f.set_variation_by_axes([100, min(96, max(17, sz / S)), 400, weight])
            return f
        except (OSError, AttributeError, ValueError):
            pass
    try:
        f = ImageFont.truetype(os.path.join(PKG, "tool", "fonts", "Roboto.ttf"), max(8, int(sz)))
        f.set_variation_by_axes([weight, 100, 0])
        return f
    except (OSError, AttributeError, ValueError):
        return ImageFont.load_default()

def rgba(c):
    return ((c >> 16) & 255, (c >> 8) & 255, c & 255, (c >> 24) & 255)

def wrap_lines(text, font, mw, lenfn=None):
    words = text.split(" ") if text else [""]
    lines, cur = [], ""
    for w in words:
        cand = w if not cur else f"{cur} {w}"
        fits = lenfn(cand) <= mw if lenfn else font.getlength(cand) <= mw * 1.06 + 4
        if fits or not cur: cur = cand
        else: lines.append(cur); cur = w
    if cur: lines.append(cur)
    return lines

def measure(n, aw, ah):
    k = n["k"]
    if k == "sized":
        if "child" in n: return measure(n["child"], aw, ah)
        return (0 if n.get("w") is None else n["w"]), (0 if n.get("h") is None else n["h"])
    if k == "img": return n.get("w") or aw, n.get("h") or ah
    if k == "svg": return n.get("w") or 24, n.get("h") or 24
    if k == "bar": return aw, n.get("h", 6)
    if k == "pct":
        f = load_font(n.get("fs", 14), 400, n.get("ff"))
        return f.getlength("100%"), n.get("fs", 14) * 1.25
    if k == "text":
        f = load_font(n.get("fs", 14), n.get("fw", 400), n.get("ff"))
        ffp = font_file(n.get("fw", 400), n.get("ff"))
        lenfn = (lambda t: glyph_run(ffp, n.get("fs", 14) * S, t, n.get("ls", 0) * S)[1] / S) if ffp is not None and PLAT == "android" else None
        lines = wrap_lines(n["text"], f, max(20, aw), lenfn)
        mw = max((glyph_run(ffp, n.get("fs", 14) * S, ln, n.get("ls", 0) * S)[1] / S if ffp is not None and PLAT == "android" else f.getlength(ln) for ln in lines), default=0)
        lbh, _ = line_box(n, n.get("fs", 14) * S)
        return min(aw, mw), len(lines) * lbh / S
    if k == "safe":
        c = n.get("child")
        cw, ch = measure(c, aw, ah) if c else (aw, ah)
        return cw, ch + SAFE_T
    if k in ("center", "align", "exp", "clip", "blur", "box"):
        c = n.get("child")
        return measure(c, aw, ah) if c else (aw, ah)
    if k == "pad":
        p = n["p"]
        cw, ch = measure(n["child"], max(0, aw - p[0] - p[2]), ah) if n.get("child") else (0, 0)
        return cw + p[0] + p[2], ch + p[1] + p[3]
    if k == "col":
        cw, ch = 0, 0
        for c in n["children"]:
            if c["k"] == "exp": continue
            w, h = measure(c, aw, ah)
            cw = max(cw, w); ch += h
        return cw, ch
    if k == "row":
        fw, ch = 0, 0
        for c in n["children"]:
            if c["k"] == "exp": continue
            w, h = measure(c, aw, ah)
            fw += w; ch = max(ch, h)
        rem = max(0, aw - fw)
        for c in n["children"]:
            if c["k"] == "exp":
                _, h = measure(c, rem, ah)
                ch = max(ch, h)
        return aw, ch
    return aw, ah

def composite_rounded_rect(canvas, coords, radius, fill):
    ov = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    ImageDraw.Draw(ov).rounded_rectangle(coords, radius=radius, fill=fill)
    canvas.alpha_composite(ov)

def render(n, x, y, w, h, canvas, draw, pct, clip_r=0):
    k = n["k"]
    if k == "safe":
        if n.get("child"): render(n["child"], x, y + SAFE_T, w, h - SAFE_T - SAFE_B, canvas, draw, pct, clip_r)
    elif k in ("align", "exp"):
        if n.get("child"): render(n["child"], x, y, w, h, canvas, draw, pct, clip_r)
    elif k == "center":
        if n.get("child"):
            cw, ch = measure(n["child"], w, h)
            render(n["child"], x + (w - cw) / 2, y + (h - ch) / 2, cw, ch, canvas, draw, pct, clip_r)
    elif k == "pad":
        p = n["p"]
        if n.get("child"): render(n["child"], x + p[0], y + p[1], w - p[0] - p[2], h - p[1] - p[3], canvas, draw, pct, clip_r)
    elif k == "clip":
        r = n.get("r", 0)
        if n.get("child"): render(n["child"], x, y, w, h, canvas, draw, pct, r if r > 0 else clip_r)
    elif k == "blur":
        box = (max(0, int(x*S)), max(0, int(y*S)), min(int(round(W*S)), int((x+w)*S)), min(int(round(H*S)), int((y+h)*S)))
        bw, bh = box[2] - box[0], box[3] - box[1]
        if bw > 0 and bh > 0:
            sg = float(n.get("sx") or 28) * S * (0.68 if PLAT == "android" else 1.0)
            crop = canvas.crop(box).filter(ImageFilter.GaussianBlur(radius=sg))
            if clip_r > 0:
                mask = Image.new("L", (bw, bh), 0)
                mr = min(clip_r, min(w, h) / 2) * S
                ImageDraw.Draw(mask).rounded_rectangle([0, 0, bw, bh], radius=mr, fill=255)
                canvas.paste(crop, (box[0], box[1]), mask)
            else:
                canvas.paste(crop, (box[0], box[1]))
        if n.get("child"): render(n["child"], x, y, w, h, canvas, draw, pct, clip_r)
    elif k == "box":
        r = min(n.get("r", 0), min(w, h) / 2) * S
        if n.get("color"):
            composite_rounded_rect(canvas, [x*S, y*S, (x+w)*S, (y+h)*S], r, rgba(n["color"]))
        if n.get("bc") and n.get("bw", 0) > 0:
            ov = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
            ImageDraw.Draw(ov).rounded_rectangle([x*S, y*S, (x+w)*S, (y+h)*S], radius=r, outline=rgba(n["bc"]), width=max(1, int(round(n["bw"]*S))))
            canvas.alpha_composite(ov)
        if n.get("child"): render(n["child"], x, y, w, h, canvas, draw, pct, 0)
    elif k == "sized":
        if n.get("child"): render(n["child"], x, y, w, h, canvas, draw, pct, clip_r)
    elif k == "stack":
        for c in n["children"]:
            if c["k"] == "pos":
                cw, ch = measure(c["child"], w - (c.get("l") or 0) - (c.get("r") or 0), h)
                px = x + (c.get("l") or 0)
                pw = w - (c.get("l") or 0) - (c.get("r") or 0)
                if c.get("t") is not None:
                    py = y + (SAFE_T if c.get("st") else 0) + c["t"]
                elif c.get("tr") is not None:
                    py = y + h * c["tr"] + c.get("to", 0)
                elif c.get("b") is not None:
                    py = y + h - (SAFE_B if c.get("sb") else 0) - c["b"] - ch
                else: py = y
                render(c["child"], px, py, pw, ch, canvas, draw, pct, 0)
            else:
                render(c, x, y, w, h, canvas, draw, pct, 0)
    elif k == "col":
        fh = sum(measure(c, w, h)[1] for c in n["children"] if c["k"] != "exp")
        ec = sum(1 for c in n["children"] if c["k"] == "exp")
        rh = max(0, h - fh)
        cy = y + (rh / 2 if ec == 0 and n.get("ma") in ("center", "MainAxisAlignment.center") else 0)
        for c in n["children"]:
            ch = (rh / ec) if c["k"] == "exp" else measure(c, w, h)[1]
            cw = w if c["k"] in ("exp", "pad", "box", "clip", "blur", "safe") else measure(c, w, h)[0]
            render(c, x + (w - cw) / 2, cy, cw, ch, canvas, draw, pct, 0)
            cy += ch
    elif k == "row":
        fw = sum(measure(c, w, h)[0] for c in n["children"] if c["k"] != "exp")
        ec = sum(1 for c in n["children"] if c["k"] == "exp")
        rw = max(0, w - fw)
        cx = x
        for c in n["children"]:
            cw = (rw / ec) if c["k"] == "exp" else measure(c, w, h)[0]
            _, ch = measure(c, cw, h)
            render(c, cx, y + (h - ch) / 2, cw, ch, canvas, draw, pct, 0)
            cx += cw
    elif k == "img":
        fp = os.path.join(project_root, n["path"])
        if os.path.exists(fp):
            im = Image.open(fp).convert("RGBA")
            tw, th = max(1, int(w*S)), max(1, int(h*S))
            if n.get("fit") == "cover":
                rt = max(tw / im.width, th / im.height)
                im = im.transform((int(im.width*rt), int(im.height*rt)), Image.Transform.AFFINE, (1/rt, 0, 0, 0, 1/rt, 0), resample=Image.Resampling.BILINEAR)
                cx, cy = (im.width - tw) // 2, (im.height - th) // 2
                canvas.alpha_composite(im.crop((cx, cy, cx + tw, cy + th)), (int(x*S), int(y*S)))
            else:
                rt = min(tw / im.width, th / im.height)
                ow, oh = int(im.width*rt), int(im.height*rt)
                im = im.transform((ow, oh), Image.Transform.AFFINE, (1/rt, 0, 0, 0, 1/rt, 0), resample=Image.Resampling.BILINEAR)
                canvas.alpha_composite(im, (int(x*S + (tw - im.width)/2), int(y*S + (th - im.height)/2)))
    elif k == "svg":
        fp = os.path.join(project_root, n["path"])
        tw, th = max(1, int(w*S)), max(1, int(h*S))
        im = _svg_cache.get((fp, tw, th)) if "_svg_cache" in globals() else None
        if im is None and os.path.exists(fp):
            import re, xml.etree.ElementTree as ET
            def _parse_d(d):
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
            try:
                sroot = ET.parse(fp).getroot()
                vb = sroot.attrib.get("viewBox", f"0 0 {sroot.attrib.get('width', '24')} {sroot.attrib.get('height', '24')}").split()
                vw, vh = float(vb[2]), float(vb[3])
                sx_r, sy_r = tw / vw, th / vh
                im = Image.new("RGBA", (tw, th), (0, 0, 0, 0))
                sd = ImageDraw.Draw(im)
                for pel in sroot.iter():
                    if pel.tag.endswith("path") and pel.attrib.get("d"):
                        sw = max(1, int(round(float(pel.attrib.get("stroke-width", "1.5")) * sx_r)))
                        for sp in _parse_d(pel.attrib["d"]):
                            pts = [(px * sx_r, py * sy_r) for px, py in sp]
                            if len(pts) >= 2:
                                sd.line(pts, fill=(0, 0, 0, 255), width=sw, joint="curve")
                globals().setdefault("_svg_cache", {})[(fp, tw, th)] = im
            except Exception:
                im = None
        if im is not None:
            canvas.alpha_composite(im, (int(x*S), int(y*S)))
        else:
            cx, cy = (x + w/2)*S, (y + h/2)*S
            r = min(w, h)*0.3*S
            draw.ellipse([cx-r, cy-r, cx+r, cy+r], fill=(20, 20, 20, 255))
    elif k == "text":
        f = load_font(n["fs"]*S, n.get("fw", 400), n.get("ff"))
        col = rgba(n["color"])
        cy = y*S
        lh_px, base_off = line_box(n, n["fs"]*S)
        ffp = font_file(n.get("fw", 400), n.get("ff"))
        lenfn = (lambda t: glyph_run(ffp, n["fs"]*S, t, n.get("ls", 0)*S)[1]) if ffp is not None and PLAT == "android" else None
        for ln in wrap_lines(n["text"], f, max(20, w*S), lenfn):
            if ffp is not None and PLAT == "android":
                xs, lw = glyph_run(ffp, n["fs"]*S, ln, n.get("ls", 0)*S)
            else:
                xs, lw = None, f.getlength(ln)
            lx = x*S + ((w*S - lw)/2 if "center" in n.get("align", "") else 0)
            if xs is None:
                draw.text((lx, cy + base_off), ln, font=f, fill=col, anchor="ls")
            else:
                for ch, gx in zip(ln, xs):
                    draw.text((lx + gx, cy + base_off), ch, font=f, fill=col, anchor="ls")
            cy += lh_px
    elif k == "bar":
        r = min(n["r"], n["h"]/2)*S
        composite_rounded_rect(canvas, [x*S, y*S, (x+w)*S, (y+h)*S], r, rgba(n["track"]))
        fw = w * (pct / 100.0)
        if fw > 0.5:
            composite_rounded_rect(canvas, [x*S, y*S, (x+fw)*S, (y+h)*S], r, rgba(n["fill"]))
        if n.get("slider"):
            tr = 10 * S
            tx = (x + fw) * S
            ty = (y + h / 2) * S
            draw.ellipse([tx - tr, ty - tr, tx + tr, ty + tr], fill=rgba(n["fill"]))
    elif k == "pct":
        f = load_font(n["fs"]*S, 400, n.get("ff"))
        txt = f"{pct}%"
        lw = f.getlength(txt)
        draw.text((x*S + (w*S - lw)/2, y*S), txt, font=f, fill=rgba(n["color"]))

for pct in range(0, 101, 5):
    img = Image.new("RGBA", (int(round(W*S)), int(round(H*S))), (255, 255, 255, 255))
    draw = ImageDraw.Draw(img, "RGBA")
    render(spec, 0, 0, W, H, img, draw, pct)
    img.save(os.path.join(out_dir, ("flutter_android_splash_%d.png" if PLAT == "android" else "flutter_splash_%d.png") % pct))
print(f"Rendered Flutter previews in {out_dir}")
''';
  for (final plat in ['ios', 'android']) {
    final res = Process.runSync(ScreenshotRenderer._pythonExecutable(pkgRoot), [
      '-c',
      pyScript,
      specPath,
      projectRoot,
      outDir,
      plat,
      pkgRoot,
      if (device != null && plat == 'android') ...[
        '${device.widthPx},${device.heightPx},${device.scale}',
        '${device.statusBarPx ?? ''}',
        '${device.navBarPx ?? ''}',
        '${device.fontScale ?? 1.0}',
      ],
    ]);
    stdout.write(res.stdout);
    if (res.exitCode != 0) stderr.writeln(res.stderr);
  }
  File(specPath).deleteSync();
}

String _encodeIrJson(SplashNode node, String projectRoot) {
  String q(String s) =>
      '"${s.replaceAll(r'\', r'\\').replaceAll('"', r'\"').replaceAll('\n', r'\n')}"';
  switch (node) {
    case SafeAreaNode(:final child):
      return '{"k":"safe"${child != null ? ',"child":${_encodeIrJson(child, projectRoot)}' : ''}}';
    case CenterNode(:final child):
      return '{"k":"center"${child != null ? ',"child":${_encodeIrJson(child, projectRoot)}' : ''}}';
    case AlignNode(:final child):
      return '{"k":"align"${child != null ? ',"child":${_encodeIrJson(child, projectRoot)}' : ''}}';
    case ExpandedNode(:final child):
      return '{"k":"exp"${child != null ? ',"child":${_encodeIrJson(child, projectRoot)}' : ''}}';
    case PaddingNode(:final padding, :final child):
      return '{"k":"pad","p":[${padding.left},${padding.top},${padding.right},${padding.bottom}]${child != null ? ',"child":${_encodeIrJson(child, projectRoot)}' : ''}}';
    case StackNode(:final children):
      return '{"k":"stack","children":[${children.map((c) => _encodeIrJson(c, projectRoot)).join(',')}]}';
    case ColumnNode(:final children, :final mainAxisAlignment):
      return '{"k":"col","ma":${q(mainAxisAlignment)},"children":[${children.map((c) => _encodeIrJson(c, projectRoot)).join(',')}]}';
    case RowNode(:final children):
      return '{"k":"row","children":[${children.map((c) => _encodeIrJson(c, projectRoot)).join(',')}]}';
    case PositionedNode(:final child):
      return '{"k":"pos","l":${node.left ?? 'null'},"r":${node.right ?? 'null'},"t":${node.top ?? 'null'},"b":${node.bottom ?? 'null'},"tr":${node.topRelativeToHeight ?? 'null'},"to":${node.topOffset},"st":${node.usesSafeTop},"sb":${node.usesSafeBottom},"child":${_encodeIrJson(child, projectRoot)}}';
    case ClipRRectNode(:final borderRadius, :final child):
      return '{"k":"clip","r":$borderRadius${child != null ? ',"child":${_encodeIrJson(child, projectRoot)}' : ''}}';
    case BlurNode(:final child, :final sigmaX):
      return '{"k":"blur","sx":$sigmaX${child != null ? ',"child":${_encodeIrJson(child, projectRoot)}' : ''}}';
    case DecoratedBoxNode(
        :final color,
        :final borderRadius,
        :final borderColor,
        :final borderWidth,
        :final child,
      ):
      return '{"k":"box","r":$borderRadius'
          '${color != null ? ',"color":${color.value}' : ''}'
          '${borderColor != null && borderWidth > 0 ? ',"bc":${borderColor.value},"bw":$borderWidth' : ''}'
          '${child != null ? ',"child":${_encodeIrJson(child, projectRoot)}' : ''}}';
    case SizedBoxNode(:final width, :final height, :final child):
      return '{"k":"sized","w":${width ?? 'null'},"h":${height ?? 'null'}${child != null ? ',"child":${_encodeIrJson(child, projectRoot)}' : ''}}';
    case ImageAssetNode(
        :final assetPath,
        :final width,
        :final height,
        :final fit
      ):
      return '{"k":"img","path":${q(assetPath)},"w":${width ?? 'null'},"h":${height ?? 'null'},"fit":${q(fit)}}';
    case SvgAssetNode(:final assetPath, :final width, :final height):
      return '{"k":"svg","path":${q(assetPath)},"w":${width ?? 'null'},"h":${height ?? 'null'}}';
    case TextNode(:final text, :final style, :final textAlign):
      return '{"k":"text","text":${q(text)},"fs":${style.fontSize},"fw":${style.fontWeight},"ff":${q(style.fontFamily ?? '')},"lh":${style.height ?? 0},"ls":${style.letterSpacing ?? 0},"color":${style.color.value},"align":${q(textAlign)}}';
    case ProgressBarNode(
        :final trackColor,
        :final fillColor,
        :final height,
        :final borderRadius,
        :final isSlider,
      ):
      return '{"k":"bar","track":${trackColor.value},"fill":${fillColor.value},"h":$height,"r":$borderRadius${isSlider ? ',"slider":true' : ''}}';
    case PercentTextNode(:final color, :final fontSize):
      return '{"k":"pct","color":${color.value},"fs":$fontSize}';
  }
}

int _organizePerPlatformOutputs(
  String outDir,
  String projectName,
  String flavor,
) {
  const py = r'''
import os, sys
from PIL import Image

out_dir, project, flavor = sys.argv[1], sys.argv[2], sys.argv[3]
prefix = f"{project}_{flavor}"

for sub in ("android", os.path.join("ios", "storyboard"), os.path.join("ios", "native"), "flutter"):
    sub_dir = os.path.join(out_dir, sub)
    os.makedirs(sub_dir, exist_ok=True)
    for old_f in os.listdir(sub_dir):
        if old_f.endswith((".png", ".gif")):
            os.remove(os.path.join(sub_dir, old_f))

ios_dir = os.path.join(out_dir, "ios")
for old_f in os.listdir(ios_dir):
    fp = os.path.join(ios_dir, old_f)
    if os.path.isfile(fp) and old_f.endswith((".png", ".gif", ".webp")):
        os.remove(fp)

sb_src = os.path.join(out_dir, "ios_storyboard.png")
if os.path.exists(sb_src):
    Image.open(sb_src).convert("RGBA").save(
        os.path.join(out_dir, "ios", "storyboard", f"{prefix}_ios_storyboard.webp"),
        "WEBP",
        quality=90,
    )

platforms = {
    "android": ("android", "android_native", "android"),
    "ios_native": (os.path.join("ios", "native"), "ios_native", "ios_native"),
    "flutter": ("flutter", "flutter_splash", "flutter"),
    "flutter_android": ("flutter", "flutter_android_splash", "flutter_android"),
}
static_map = {0: "first_0", 50: "middle_50", 100: "end_100"}

for _, (rel_dir, base, tag) in platforms.items():
    frames = []
    durations = []
    pcts = list(range(0, 101, 5))
    for pct in pcts:
        src = os.path.join(out_dir, f"{base}_{pct}.png")
        if os.path.exists(src):
            im = Image.open(src).convert("RGB")
            if pct in static_map:
                im.save(os.path.join(out_dir, rel_dir, f"{prefix}_{tag}_{static_map[pct]}.webp"), "WEBP", quality=90)
            frames.append(im)
            if pct == 0:
                durations.append(900)
            elif pct == 100:
                durations.append(1100)
            else:
                durations.append(210)

    if frames:
        frames[0].save(
            os.path.join(out_dir, rel_dir, f"{prefix}_{tag}_flow.webp"),
            "WEBP",
            save_all=True,
            append_images=frames[1:],
            duration=durations,
            loop=0,
            quality=90,
        )

for f in os.listdir(out_dir):
    fp = os.path.join(out_dir, f)
    if os.path.isfile(fp) and f.endswith((".png", ".gif")):
        os.remove(fp)

def compare_images(im_a, im_b):
    a = im_a.convert("RGB")
    b = im_b.convert("RGB").resize(a.size, Image.Resampling.BILINEAR)
    pa = a.tobytes()
    pb = b.tobytes()
    n = len(pa)
    total_diff = 0
    close_px = 0
    for i in range(0, n, 3):
        dr = abs(pa[i] - pb[i])
        dg = abs(pa[i + 1] - pb[i + 1])
        db = abs(pa[i + 2] - pb[i + 2])
        total_diff += dr + dg + db
        if max(dr, dg, db) <= 20:
            close_px += 1
    px_count = n // 3
    sim = (1.0 - (total_diff / (n * 255.0))) * 100.0
    match_pct = (close_px / px_count) * 100.0
    return sim, match_pct

print(f"Organized WebP previews for {project}/{flavor}")

flt_dir = os.path.join(out_dir, "flutter")
and_dir = os.path.join(out_dir, "android")
ios_n_dir = os.path.join(out_dir, "ios", "native")
ios_sb_p = os.path.join(out_dir, "ios", "storyboard", f"{prefix}_ios_storyboard.webp")

failures = []
for state in ("first_0", "middle_50", "end_100"):
    fp = os.path.join(flt_dir, f"{prefix}_flutter_{state}.webp")
    if not os.path.exists(fp):
        continue
    fim = Image.open(fp)
    for plat, pdir, tag, thresh in (("android", and_dir, "android", 99.0), ("ios_native", ios_n_dir, "ios_native", 98.0)):
        if plat == "android":
            ap = os.path.join(flt_dir, f"{prefix}_flutter_android_{state}.webp")
            fim_p = Image.open(ap) if os.path.exists(ap) else fim
        else:
            fim_p = fim
        tp = os.path.join(pdir, f"{prefix}_{tag}_{state}.webp")
        if os.path.exists(tp):
            sim, mp = compare_images(fim_p, Image.open(tp))
            print(f"  [pixel-check] {flavor} {state} flutter vs {plat}: similarity={sim:.2f}% within_tol={mp:.1f}%")
            if sim < thresh:
                failures.append(f"{flavor} {state} {plat}: {sim:.2f}% < {thresh}%")
    if state == "first_0" and os.path.exists(ios_sb_p):
        sim, mp = compare_images(fim, Image.open(ios_sb_p))
        print(f"  [pixel-check] {flavor} first_0 flutter vs ios_storyboard: similarity={sim:.2f}% within_tol={mp:.1f}%")
        if sim < 98.0:
            failures.append(f"{flavor} first_0 ios_storyboard: {sim:.2f}% < 98.0%")

flt_flow = os.path.join(flt_dir, f"{prefix}_flutter_flow.webp")
if os.path.exists(flt_flow):
    for plat, pdir, tag, thresh in (("android", and_dir, "android", 99.0), ("ios_native", ios_n_dir, "ios_native", 98.0)):
        fpth = os.path.join(flt_dir, f"{prefix}_flutter_android_flow.webp") if plat == "android" else flt_flow
        ff = Image.open(fpth if os.path.exists(fpth) else flt_flow)
        tflow = os.path.join(pdir, f"{prefix}_{tag}_flow.webp")
        if os.path.exists(tflow):
            tf = Image.open(tflow)
            cnt = min(getattr(ff, "n_frames", 1), getattr(tf, "n_frames", 1))
            sims = []
            for idx in range(cnt):
                ff.seek(idx)
                tf.seek(idx)
                s, _ = compare_images(ff, tf)
                sims.append(s)
            if sims:
                min_s = min(sims)
                print(f"  [pixel-check] {flavor} flow ({cnt} frames) flutter vs {plat}: avg={sum(sims)/len(sims):.2f}% min={min_s:.2f}%")
                if min_s < thresh:
                    failures.append(f"{flavor} flow {plat}: min {min_s:.2f}% < {thresh}%")

if failures:
    print("PIXEL CHECK FAILED:\n  " + "\n  ".join(failures))
    sys.exit(1)
''';
  final res = Process.runSync(
    ScreenshotRenderer._pythonExecutable(
      ScreenshotRenderer.packageRoot(),
    ),
    ['-c', py, outDir, projectName, flavor],
  );
  stdout.write(res.stdout);
  if (res.exitCode != 0) stderr.writeln(res.stderr);
  return res.exitCode;
}
