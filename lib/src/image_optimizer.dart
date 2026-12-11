import 'dart:io';
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;

/// Options for the automatic splash image optimizer.
class ImageOptimizerOptions {
  const ImageOptimizerOptions({
    this.enabled = true,
    this.maxWidth = 1920,
    this.quality = 80,
    this.androidWebp = true,
    this.fitToLayout = true,
    this.densityScale = 4,
    this.iosQuality,
    this.iosFormat = 'auto',
    this.effort = 6,
    this.preset = 'default',
    this.lossless = false,
    this.alphaQuality = 100,
    this.sharpYuv = false,
    this.exclude = const [],
    this.overrides = const {},
    this.blurPlaceholder = false,
    this.blurSize = 32,
    this.blurFadeMs = 0,
  });

  /// Parses `image_optimization: false` or a map; see the README for keys.
  factory ImageOptimizerOptions.fromYaml(
    Object? raw, {
    ImageOptimizerOptions fallback = const ImageOptimizerOptions(),
  }) {
    if (raw == null) return fallback;
    if (raw is bool) return fallback.copyWith(enabled: raw);
    if (raw is! Map) return fallback;

    int? intIn(String key, int lo, int hi) {
      final v = raw[key];
      return v is int ? v.clamp(lo, hi) : null;
    }

    final mw = raw['max_width'];
    final preset = raw['preset']?.toString();
    final iosFormat = raw['ios_format']?.toString();
    final exclude = raw['exclude'];
    final rawOverrides = raw['overrides'];
    final overrides = <String, ImageOptimizerOptions>{...fallback.overrides};
    if (rawOverrides is Map) {
      for (final e in rawOverrides.entries) {
        final v = e.value;
        overrides[e.key.toString()] = v is Map || v is bool
            ? ImageOptimizerOptions.fromYaml(v, fallback: fallback)
                .copyWith(overrides: const {}, exclude: const [])
            : fallback;
      }
    }
    return fallback.copyWith(
      enabled: raw['enabled'] is bool ? raw['enabled'] as bool : null,
      maxWidth: mw is int ? mw : null,
      clearMaxWidth: mw == false,
      quality: intIn('quality', 1, 100),
      iosQuality: intIn('ios_quality', 1, 100),
      androidWebp:
          raw['android_webp'] is bool ? raw['android_webp'] as bool : null,
      fitToLayout:
          raw['fit_to_layout'] is bool ? raw['fit_to_layout'] as bool : null,
      densityScale: intIn('density_scale', 1, 8),
      iosFormat: const {'auto', 'jpeg', 'png', 'original'}.contains(iosFormat)
          ? iosFormat
          : null,
      effort: intIn('effort', 0, 6),
      preset: _presets.contains(preset) ? preset : null,
      lossless: raw['lossless'] is bool ? raw['lossless'] as bool : null,
      alphaQuality: intIn('alpha_quality', 0, 100),
      sharpYuv: raw['sharp_yuv'] is bool ? raw['sharp_yuv'] as bool : null,
      exclude:
          exclude is List ? exclude.map((e) => e.toString()).toList() : null,
      overrides: overrides,
      blurPlaceholder: raw['blur_placeholder'] is bool
          ? raw['blur_placeholder'] as bool
          : null,
      blurSize: intIn('blur_size', 4, 128),
      blurFadeMs: intIn('blur_fade_ms', 0, 2000),
    );
  }

  /// Disabled optimizer: assets are copied untouched.
  static const disabled = ImageOptimizerOptions(enabled: false);

  static const _presets = {
    'default',
    'photo',
    'picture',
    'drawing',
    'icon',
    'text',
  };

  /// Enable or disable image optimization. Default: true.
  final bool enabled;

  /// Downscale images wider than this, or `null` to keep dimensions.
  final int? maxWidth;

  /// Compression quality (1-100). Default: 80.
  final int quality;

  /// Convert Android rasters to WebP when `cwebp` is installed.
  final bool androidWebp;

  /// Downscale images used at a small explicit size in the splash layout
  /// (e.g. a 70dp logo) to `size * densityScale` pixels.
  final bool fitToLayout;

  /// Pixel density assumed for [fitToLayout]. Default: 4 (xxxhdpi).
  final int densityScale;

  /// JPEG quality for iOS; falls back to [quality].
  final int? iosQuality;

  /// iOS output: `auto` (JPEG when opaque, else PNG), `jpeg`, `png`,
  /// or `original` (only downscale, keep format).
  final String iosFormat;

  /// WebP encoder effort 0-6 (`cwebp -m`). Default: 6 (smallest).
  final int effort;

  /// WebP preset: default, photo, picture, drawing, icon, text.
  final String preset;

  /// Lossless WebP (large, pixel-exact). Default: false.
  final bool lossless;

  /// WebP alpha-channel quality 0-100. Default: 100.
  final int alphaQuality;

  /// Slower, sharper RGB->YUV conversion for WebP. Default: false.
  final bool sharpYuv;

  /// Asset paths copied untouched.
  final List<String> exclude;

  /// Show a tiny blurred copy of large images first and cross-fade to the
  /// full image once it is decoded off the main thread. Default: false.
  final bool blurPlaceholder;

  /// Longest side in px of the blur placeholder. Default: 32.
  final int blurSize;

  /// Cross-fade duration in ms. Default: 150.
  final int blurFadeMs;

  /// Per-asset overrides keyed by the asset path used in the splash.
  final Map<String, ImageOptimizerOptions> overrides;

  /// Options for one asset: honors [exclude] and [overrides].
  ImageOptimizerOptions forAsset(String assetPath) {
    if (!enabled) return this;
    if (exclude.contains(assetPath)) return disabled;
    return overrides[assetPath] ?? this;
  }

  ImageOptimizerOptions copyWith({
    bool? enabled,
    int? maxWidth,
    bool clearMaxWidth = false,
    int? quality,
    bool? androidWebp,
    bool? fitToLayout,
    int? densityScale,
    int? iosQuality,
    String? iosFormat,
    int? effort,
    String? preset,
    bool? lossless,
    int? alphaQuality,
    bool? sharpYuv,
    List<String>? exclude,
    Map<String, ImageOptimizerOptions>? overrides,
    bool? blurPlaceholder,
    int? blurSize,
    int? blurFadeMs,
  }) =>
      ImageOptimizerOptions(
        enabled: enabled ?? this.enabled,
        maxWidth: clearMaxWidth ? null : (maxWidth ?? this.maxWidth),
        quality: quality ?? this.quality,
        androidWebp: androidWebp ?? this.androidWebp,
        fitToLayout: fitToLayout ?? this.fitToLayout,
        densityScale: densityScale ?? this.densityScale,
        iosQuality: iosQuality ?? this.iosQuality,
        iosFormat: iosFormat ?? this.iosFormat,
        effort: effort ?? this.effort,
        preset: preset ?? this.preset,
        lossless: lossless ?? this.lossless,
        alphaQuality: alphaQuality ?? this.alphaQuality,
        sharpYuv: sharpYuv ?? this.sharpYuv,
        exclude: exclude ?? this.exclude,
        overrides: overrides ?? this.overrides,
        blurPlaceholder: blurPlaceholder ?? this.blurPlaceholder,
        blurSize: blurSize ?? this.blurSize,
        blurFadeMs: blurFadeMs ?? this.blurFadeMs,
      );

  /// Effective max width for an image displayed at [layoutWidth] logical px.
  int? effectiveMaxWidth(double? layoutWidth) {
    final cap = maxWidth;
    if (!fitToLayout || layoutWidth == null || layoutWidth <= 0) return cap;
    final fit = (layoutWidth * densityScale).ceil();
    return cap == null || fit < cap ? fit : cap;
  }
}

/// Result of optimizing one raster image.
class OptimizedImage {
  const OptimizedImage(this.bytes, this.extension);

  final Uint8List bytes;

  /// File extension including the dot, e.g. `.webp`.
  final String extension;
}

/// Downscales and recompresses raster splash assets.
abstract final class ImageOptimizer {
  /// Tiny blurred copy of [src] for use as a placeholder, or `null` when the
  /// image is not raster or too small to be worth a placeholder.
  static OptimizedImage? blurPlaceholder(
    File src,
    ImageOptimizerOptions options, {
    double? layoutWidth,
  }) {
    if (!options.blurPlaceholder) return null;
    final ext = p.extension(src.path).toLowerCase();
    if (!_rasterExtensions.contains(ext)) return null;
    if (layoutWidth != null && layoutWidth < 150) return null;
    final decoded = img.decodeImage(src.readAsBytesSync());
    if (decoded == null || decoded.width < 200) return null;
    final landscape = decoded.width >= decoded.height;
    final small = img.copyResize(
      decoded,
      width: landscape ? options.blurSize : null,
      height: landscape ? null : options.blurSize,
      interpolation: img.Interpolation.average,
    );
    final blurred = img.gaussianBlur(small, radius: 1);
    final alpha = _hasTransparency(blurred);
    return OptimizedImage(
      Uint8List.fromList(
        alpha ? img.encodePng(blurred) : img.encodeJpg(blurred, quality: 70),
      ),
      alpha ? '.png' : '.jpg',
    );
  }

  static const _rasterExtensions = {'.png', '.jpg', '.jpeg'};

  static bool? _cwebpAvailable;

  static bool get cwebpAvailable =>
      _cwebpAvailable ??= Process.runSync('which', ['cwebp']).exitCode == 0;

  /// Returns the optimized image, or `null` when [src] should be copied as is.
  static OptimizedImage? optimize(
    File src,
    ImageOptimizerOptions options, {
    required bool android,
    double? layoutWidth,
  }) {
    if (!options.enabled) return null;
    final ext = p.extension(src.path).toLowerCase();
    if (!_rasterExtensions.contains(ext)) return null;

    final original = src.readAsBytesSync();
    final decoded = img.decodeImage(original);
    if (decoded == null) return null;

    var image = decoded;
    final maxWidth = options.effectiveMaxWidth(layoutWidth);
    final resized = maxWidth != null && image.width > maxWidth;
    if (resized) image = img.copyResize(image, width: maxWidth);

    if (android && options.androidWebp && cwebpAvailable) {
      final webp = _encodeWebp(image, options);
      if (webp != null && (resized || webp.length < original.length)) {
        return OptimizedImage(webp, '.webp');
      }
    }

    final hasAlpha = _hasTransparency(image);
    final format =
        options.iosFormat == 'auto' || options.iosFormat == 'original'
            ? (options.iosFormat == 'original'
                ? (ext == '.png' ? 'png' : 'jpeg')
                : (hasAlpha ? 'png' : 'jpeg'))
            : options.iosFormat;
    final usePng = format == 'png' || (format == 'jpeg' && hasAlpha);
    final quality =
        android ? options.quality : options.iosQuality ?? options.quality;
    final encoded = usePng
        ? img.encodePng(image, level: 9)
        : img.encodeJpg(image, quality: quality);
    final sameFormat = usePng == (ext == '.png');
    if (!resized && sameFormat && encoded.length >= original.length) {
      return null;
    }
    return OptimizedImage(
      Uint8List.fromList(encoded),
      usePng ? '.png' : '.jpg',
    );
  }

  static bool _hasTransparency(img.Image image) {
    if (!image.hasAlpha) return false;
    for (final px in image) {
      if (px.a < px.maxChannelValue) return true;
    }
    return false;
  }

  static Uint8List? _encodeWebp(img.Image image, ImageOptimizerOptions o) {
    final tmp = Directory.systemTemp.createTempSync('splash_img_');
    try {
      final input = File(p.join(tmp.path, 'in.png'))
        ..writeAsBytesSync(img.encodePng(image));
      final output = p.join(tmp.path, 'out.webp');
      final res = Process.runSync('cwebp', [
        '-quiet',
        if (o.lossless) '-lossless' else ...['-q', '${o.quality}'],
        '-alpha_q',
        '${o.alphaQuality}',
        '-m',
        '${o.effort}',
        if (o.preset != 'default') ...['-preset', o.preset],
        if (o.sharpYuv) '-sharp_yuv',
        input.path,
        '-o',
        output,
      ]);
      if (res.exitCode != 0) return null;
      return File(output).readAsBytesSync();
    } finally {
      tmp.deleteSync(recursive: true);
    }
  }
}
