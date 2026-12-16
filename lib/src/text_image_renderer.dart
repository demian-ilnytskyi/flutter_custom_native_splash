import 'dart:convert';
import 'dart:io';

import 'package:flutter_custom_native_splash/src/splash_ir.dart';

typedef TextImage = ({String name, double width, double height});

abstract final class TextImageRenderer {
  static const outScale = 3;

  static String? _python;
  static bool _probed = false;

  static String? get python {
    if (_probed) return _python;
    _probed = true;
    final env = Platform.environment['SPLASH_PYTHON'];
    for (final exe in [if (env != null) env, 'python3', 'python']) {
      try {
        if (Process.runSync(exe, ['-c', 'import PIL']).exitCode == 0) {
          return _python = exe;
        }
      } on ProcessException {
        continue;
      }
    }
    return _python = _bootstrap();
  }

  static String? _bootstrap() {
    final home = Platform.environment['HOME'] ??
        Platform.environment['USERPROFILE'] ??
        Directory.systemTemp.path;
    final venv = '$home/.cache/flutter_custom_native_splash/venv';
    final bin =
        Platform.isWindows ? '$venv/Scripts/python.exe' : '$venv/bin/python3';
    bool ok() {
      try {
        return Process.runSync(bin, ['-c', 'import PIL']).exitCode == 0;
      } on ProcessException {
        return false;
      }
    }

    if (ok()) return bin;
    stderr.writeln(
      'flutter_custom_native_splash: Pillow not found, installing into $venv',
    );
    for (final exe in ['python3', 'python']) {
      try {
        final mk = Process.runSync(exe, ['-m', 'venv', venv]);
        if (mk.exitCode != 0) continue;
        Process.runSync(bin, ['-m', 'pip', 'install', '--quiet', 'pillow']);
        if (ok()) return bin;
      } on ProcessException {
        continue;
      }
    }
    stderr.writeln(
      'flutter_custom_native_splash: Pillow unavailable, iOS storyboard '
      'falls back to system fonts (text will not match Flutter). '
      'Install Pillow or set SPLASH_PYTHON.',
    );
    return null;
  }

  static bool get available => python != null;

  static const _tagScript = '''
import sys, io, os
from PIL import Image, ImageCms
p3path = '/System/Library/ColorSync/Profiles/Display P3.icc'
srgb = ImageCms.createProfile('sRGB')
srgbb = ImageCms.ImageCmsProfile(srgb).tobytes()
p3 = ImageCms.getOpenProfile(p3path) if os.path.exists(p3path) else None
p3b = open(p3path, 'rb').read() if p3 else None
def desc(b):
    try:
        return ImageCms.getProfileDescription(ImageCms.ImageCmsProfile(io.BytesIO(b)))
    except Exception:
        return ''
for f in sys.argv[1:]:
    try:
        im = Image.open(f)
        fmt = im.format
        prof = im.info.get('icc_profile')
        if prof and 'P3' in desc(prof):
            continue
        im.load()
        alpha = None
        if im.mode in ('RGBA', 'LA', 'PA') or 'transparency' in im.info:
            im = im.convert('RGBA')
            alpha = im.getchannel('A')
        rgb = im.convert('RGB')
        src = ImageCms.ImageCmsProfile(io.BytesIO(prof)) if prof else ImageCms.ImageCmsProfile(srgb)
        if p3 is not None:
            rgb = ImageCms.profileToProfile(rgb, src, p3, outputMode='RGB', renderingIntent=1)
            out_prof = p3b
        else:
            out_prof = srgbb
        if alpha is not None:
            rgb.putalpha(alpha)
        if fmt == 'JPEG':
            rgb.convert('RGB').save(f, 'JPEG', quality=95, subsampling=0, icc_profile=out_prof)
        else:
            rgb.save(f, 'PNG', icc_profile=out_prof)
    except Exception:
        pass
''';

  static const _frostScript = '''
import sys, json
from PIL import Image, ImageFilter, ImageDraw
a = json.loads(sys.argv[1])
bg = Image.open(a['bg']).convert('RGB')
W, H = a['w'], a['h']
s = max(W / bg.width, H / bg.height)
rw, rh = round(bg.width * s), round(bg.height * s)
bg = bg.resize((rw, rh), Image.LANCZOS)
l, t = (rw - W) // 2, (rh - H) // 2
canvas = bg.crop((l, t, l + W, t + H))
x, y, cw, ch = a['x'], a['y'], a['cw'], a['ch']
card = canvas.crop((x, y, x + cw, y + ch)).filter(
    ImageFilter.GaussianBlur(a['sigma']))
tr, tg, tb, ta = a['tint']
card = Image.blend(card, Image.new('RGB', card.size, (tr, tg, tb)), ta / 255.0)
canvas.save(a['out'], 'PNG')
ss = 4
mask = Image.new('L', (cw * ss, ch * ss), 0)
ImageDraw.Draw(mask).rounded_rectangle(
    (0, 0, cw * ss - 1, ch * ss - 1), radius=a['rad'] * ss, fill=255)
mask = mask.resize((cw, ch), Image.LANCZOS)
card = card.convert('RGBA')
card.putalpha(mask)
card.save(a['card'], 'PNG')
''';

  static bool frostedCard({
    required String bgPath,
    required int width,
    required int height,
    required int x,
    required int y,
    required int cardWidth,
    required int cardHeight,
    required double sigma,
    required double radius,
    required SplashColor tint,
    required String outPath,
    required String cardOutPath,
  }) {
    if (!available) return false;
    final args = jsonEncode({
      'bg': bgPath,
      'w': width,
      'h': height,
      'x': x,
      'y': y,
      'cw': cardWidth,
      'ch': cardHeight,
      'sigma': sigma,
      'rad': radius,
      'tint': [tint.red, tint.green, tint.blue, tint.alpha],
      'out': outPath,
      'card': cardOutPath,
    });
    final res = Process.runSync(python!, ['-c', _frostScript, args]);
    return res.exitCode == 0 &&
        File(outPath).existsSync() &&
        File(cardOutPath).existsSync();
  }

  static void tagSrgb(Iterable<String> files) {
    if (!available) return;
    final list = files.where((f) => File(f).existsSync()).toList();
    if (list.isEmpty) return;
    Process.runSync(python!, ['-c', _tagScript, ...list]);
  }

  static String imageName({
    required String text,
    required String fontKey,
    required double fontSize,
    required double letterSpacing,
    required double? height,
    required SplashColor color,
  }) {
    var h = 0x811c9dc5;
    for (final c in '$text|$fontKey|$fontSize|$letterSpacing|$height|'
            '${color.value}'
        .codeUnits) {
      h = ((h ^ c) * 0x01000193) & 0xffffffff;
    }
    return 'splash_txt_${h.toRadixString(16).padLeft(8, '0')}';
  }

  /// Renders [text] with Flutter-compatible layout (no CoreText tracking) into
  /// [outPath] and returns its size in points, or `null` when unavailable.
  static ({double width, double height})? render({
    required String fontPath,
    required String text,
    required double fontSize,
    required double letterSpacing,
    required double? height,
    required SplashColor color,
    required String outPath,
    double? maxWidth,
  }) {
    if (!available || !File(fontPath).existsSync()) return null;
    final args = jsonEncode({
      'font': fontPath,
      'text': text,
      'size': fontSize * outScale,
      'ls': letterSpacing * outScale,
      'height': height,
      'color': [color.red, color.green, color.blue, color.alpha],
      'out': outPath,
      'maxw': maxWidth == null ? null : maxWidth * outScale,
    });
    final res = Process.runSync(python!, ['-c', _script, args]);
    if (res.exitCode != 0) return null;
    final parts = (res.stdout as String).trim().split(' ');
    if (parts.length != 2) return null;
    return (
      width: int.parse(parts[0]) / outScale,
      height: int.parse(parts[1]) / outScale,
    );
  }

  static const _script = '''
import sys, json, math
from PIL import Image, ImageDraw, ImageFont, ImageCms
a = json.loads(sys.argv[1])
size = a['size']
font = ImageFont.truetype(a['font'], size=size)
text = a['text']
ls = a['ls']
asc, desc = font.getmetrics()
def advs(t):
    out = []
    for i, ch in enumerate(t):
        if i + 1 < len(t):
            v = font.getlength(t[i:i+2]) - font.getlength(t[i+1])
        else:
            v = font.getlength(ch)
        out.append(v + ls)
    return out
maxw = a.get('maxw')
lines = [text]
if maxw:
    lines = []
    cur = ''
    for word in text.split(' '):
        cand = word if not cur else cur + ' ' + word
        if cur and sum(advs(cand)) > maxw:
            lines.append(cur)
            cur = word
        else:
            cur = cand
    lines.append(cur)
lh = a['height']
box = (asc + desc) if not lh else size * lh
lineh = int(math.ceil(box))
ladv = [advs(t) for t in lines]
w = int(math.ceil(max(sum(x) for x in ladv))) + 2
h = lineh * len(lines)
base = box * asc / float(asc + desc)
mask = Image.new('L', (w, h), 0)
d = ImageDraw.Draw(mask)
for li, t in enumerate(lines):
    x = 1.0
    for i, ch in enumerate(t):
        d.text((x, li * box + base), ch, font=font, fill=255, anchor='ls')
        x += ladv[li][i]
r, g, b, al = a['color']
solid = Image.new('RGBA', (w, h), (r, g, b, 255))
alpha = mask.point(lambda v: v * al // 255)
solid.putalpha(alpha)
icc = ImageCms.ImageCmsProfile(ImageCms.createProfile('sRGB')).tobytes()
solid.save(a['out'], icc_profile=icc)
print(w, h)
''';
}
