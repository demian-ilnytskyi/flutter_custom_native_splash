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
adv = []
for i, ch in enumerate(text):
    if i + 1 < len(text):
        v = font.getlength(text[i:i+2]) - font.getlength(text[i+1])
    else:
        v = font.getlength(ch)
    adv.append(v + ls)
total = sum(adv)
w = int(math.ceil(total)) + 2
lh = a['height']
box = (asc + desc) if not lh else size * lh
h = int(math.ceil(box))
base = box * asc / float(asc + desc)
img = Image.new('RGBA', (w, h), (0, 0, 0, 0))
mask = Image.new('L', (w, h), 0)
d = ImageDraw.Draw(mask)
x = 1.0
for i, ch in enumerate(text):
    d.text((x, base), ch, font=font, fill=255, anchor='ls')
    x += adv[i]
r, g, b, al = a['color']
solid = Image.new('RGBA', (w, h), (r, g, b, 255))
alpha = mask.point(lambda v: v * al // 255)
solid.putalpha(alpha)
icc = ImageCms.ImageCmsProfile(ImageCms.createProfile('sRGB')).tobytes()
solid.save(a['out'], icc_profile=icc)
print(w, h)
''';
}
