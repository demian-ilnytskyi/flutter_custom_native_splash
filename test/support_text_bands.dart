import 'dart:typed_data';

import 'package:image/image.dart' as img;

class Band {
  const Band(this.top, this.bottom, this.left, this.right);
  final int top;
  final int bottom;
  final int left;
  final int right;
}

bool _isWhite(img.Pixel q) => q.r > 235 && q.g > 235 && q.b > 235;

bool _isGold(img.Pixel q) => q.r > 200 && q.g > 150 && q.g < 215 && q.b < 130;

Band? _band(
  img.Image im,
  bool Function(img.Pixel) match,
  double fromFraction,
  double toFraction,
) {
  int? top;
  int? bottom;
  int? left;
  int? right;
  final y0 = (im.height * fromFraction).toInt();
  final y1 = (im.height * toFraction).toInt();
  for (var y = y0; y < y1; y++) {
    for (var x = 0; x < im.width; x++) {
      if (!match(im.getPixel(x, y))) continue;
      top ??= y;
      bottom = y;
      left = left == null || x < left ? x : left;
      right = right == null || x > right ? x : right;
    }
  }
  return top == null ? null : Band(top, bottom!, left!, right!);
}

({Band? header, Band? title, Band? subtitle}) varsityBands(Uint8List png) {
  final im = img.decodePng(png)!;
  return (
    header: _band(im, _isGold, 0, 0.12),
    title: _band(im, _isWhite, 0.6, 0.7),
    subtitle: _band(im, _isGold, 0.68, 0.74),
  );
}
