import 'package:flutter_custom_native_splash/src/yaml_config.dart';

/// Platform-agnostic brightness for light/dark splash parsing.
enum Brightness { light, dark }

/// Platform-agnostic ARGB color value.
class SplashColor {
  const SplashColor(this.value);

  /// Parses `#RRGGBB` or `#AARRGGBB` (with or without `#`).
  factory SplashColor.fromHex(String hex) {
    final cleaned = hex.trim().replaceFirst('#', '');
    if (cleaned.length == 6) {
      return SplashColor(0xFF000000 | int.parse(cleaned, radix: 16));
    }
    if (cleaned.length == 8) {
      return SplashColor(int.parse(cleaned, radix: 16));
    }
    throw ArgumentError.value(
      hex,
      'hex',
      'Expected 6-digit or 8-digit hex color',
    );
  }

  /// 32-bit ARGB color integer (`0xAARRGGBB`).
  final int value;

  int get alpha => (value >> 24) & 0xFF;
  int get red => (value >> 16) & 0xFF;
  int get green => (value >> 8) & 0xFF;
  int get blue => value & 0xFF;
  double get alphaFraction => alpha / 255.0;

  String toHexRgb() =>
      '#${(value & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

  String toHexArgb() =>
      '#${value.toRadixString(16).padLeft(8, '0').toUpperCase()}';
}

/// Edge insets in logical pixels (dp / pt).
class SplashEdgeInsets {
  const SplashEdgeInsets({
    this.left = 0,
    this.top = 0,
    this.right = 0,
    this.bottom = 0,
  });

  const SplashEdgeInsets.all(double value)
      : left = value,
        top = value,
        right = value,
        bottom = value;

  const SplashEdgeInsets.symmetric({
    double horizontal = 0,
    double vertical = 0,
  })  : left = horizontal,
        right = horizontal,
        top = vertical,
        bottom = vertical;

  final double left;
  final double top;
  final double right;
  final double bottom;
}

/// Platform-agnostic text styling.
class SplashTextStyle {
  const SplashTextStyle({
    this.fontSize = 14,
    this.fontWeight = 400,
    this.color = const SplashColor(0xFF111827),
    this.height,
    this.fontFamily,
    this.letterSpacing,
  });

  final double fontSize;
  final int fontWeight;
  final SplashColor color;
  final double? height;
  final String? fontFamily;

  /// Letter spacing in logical pixels, `null` when the style has none.
  final double? letterSpacing;
}

/// `flutter_screenutil` design size and text adaptation mode.
class ScreenUtilSpec {
  const ScreenUtilSpec({
    required this.designWidth,
    required this.designHeight,
    this.minTextAdapt = true,
  });

  final double designWidth;
  final double designHeight;
  final bool minTextAdapt;
}

/// Root intermediate representation of a splash screen.
class SplashScreenIr {
  const SplashScreenIr({
    required this.root,
    this.backgroundColor = const SplashColor(0xFFFFFFFF),
    this.screenUtil,
    this.scales = const {},
  });

  final SplashNode root;
  final SplashColor backgroundColor;

  /// `flutter_screenutil` design size when the project scales its sizes.
  final ScreenUtilSpec? screenUtil;

  /// Scale kind (`w`, `h`, `m`) per numeric field, keyed by node identity
  /// then field name. Values stay at design-size scale.
  final Map<SplashNode, Map<String, String>> scales;

  /// Collects all asset paths referenced anywhere in [root].
  Set<String> collectAssets() {
    final assets = <String>{};
    _collect(root, assets);
    return assets;
  }

  /// Largest explicit layout width (logical px) per asset; `null` when any
  /// usage has no explicit width (e.g. a full-screen background).
  Map<String, double?> collectAssetWidths() {
    final widths = <String, double?>{};
    _collectWidths(root, widths);
    return widths;
  }

  static void _addWidth(Map<String, double?> out, String path, double? w) {
    if (!out.containsKey(path)) {
      out[path] = w;
    } else if (out[path] != null) {
      out[path] = w == null ? null : (w > out[path]! ? w : out[path]);
    }
  }

  static void _collectWidths(SplashNode node, Map<String, double?> out) {
    switch (node) {
      case ImageAssetNode(:final assetPath, :final width):
        _addWidth(out, assetPath, width);
      case SvgAssetNode(:final assetPath, :final width):
        _addWidth(out, assetPath, width);
      case StackNode(:final children):
      case ColumnNode(:final children):
      case RowNode(:final children):
        for (final child in children) {
          _collectWidths(child, out);
        }
      case PositionedNode(:final child):
        _collectWidths(child, out);
      case CenterNode(:final child):
      case AlignNode(:final child):
      case PaddingNode(:final child):
      case ExpandedNode(:final child):
      case SafeAreaNode(:final child):
      case DecoratedBoxNode(:final child):
      case ClipRRectNode(:final child):
      case BlurNode(:final child):
      case SizedBoxNode(:final child):
        if (child != null) _collectWidths(child, out);
      case TextNode():
      case ProgressBarNode():
      case PercentTextNode():
        break;
    }
  }

  /// Characters used per custom font face (`family|weight`) in [root].
  Map<String, Set<int>> collectFontUsage() {
    final out = <String, Set<int>>{};
    _collectFonts(root, out);
    return out;
  }

  static void _collectFonts(SplashNode node, Map<String, Set<int>> out) {
    switch (node) {
      case TextNode(:final text, :final style):
        final family = style.fontFamily;
        if (family != null && family.isNotEmpty) {
          (out['$family|${style.fontWeight}'] ??= <int>{}).addAll(text.runes);
        }
      case StackNode(:final children):
      case ColumnNode(:final children):
      case RowNode(:final children):
        for (final child in children) {
          _collectFonts(child, out);
        }
      case PositionedNode(:final child):
        _collectFonts(child, out);
      case CenterNode(:final child):
      case AlignNode(:final child):
      case PaddingNode(:final child):
      case ExpandedNode(:final child):
      case SafeAreaNode(:final child):
      case DecoratedBoxNode(:final child):
      case ClipRRectNode(:final child):
      case BlurNode(:final child):
      case SizedBoxNode(:final child):
        if (child != null) _collectFonts(child, out);
      case ImageAssetNode():
      case SvgAssetNode():
      case ProgressBarNode():
      case PercentTextNode():
        break;
    }
  }

  static void _collect(SplashNode node, Set<String> out) {
    switch (node) {
      case ImageAssetNode(:final assetPath):
        out.add(assetPath);
      case SvgAssetNode(:final assetPath):
        out.add(assetPath);
      case StackNode(:final children):
      case ColumnNode(:final children):
      case RowNode(:final children):
        for (final child in children) {
          _collect(child, out);
        }
      case PositionedNode(:final child):
        _collect(child, out);
      case CenterNode(:final child):
      case AlignNode(:final child):
      case PaddingNode(:final child):
      case ExpandedNode(:final child):
      case SafeAreaNode(:final child):
      case DecoratedBoxNode(:final child):
      case ClipRRectNode(:final child):
      case BlurNode(:final child):
      case SizedBoxNode(:final child):
        if (child != null) _collect(child, out);
      case TextNode():
      case ProgressBarNode():
      case PercentTextNode():
        break;
    }
  }
}

/// Sealed hierarchy of platform-agnostic splash UI nodes.
sealed class SplashNode {
  const SplashNode();
}

class StackNode extends SplashNode {
  const StackNode({this.children = const [], this.expand = false});
  final List<SplashNode> children;
  final bool expand;
}

class PositionedNode extends SplashNode {
  const PositionedNode({
    required this.child,
    this.top,
    this.bottom,
    this.left,
    this.right,
    this.topRelativeToHeight,
    this.topOffset = 0,
    this.usesSafeTop = false,
    this.usesSafeBottom = false,
  });

  final SplashNode child;
  final double? top;
  final double? bottom;
  final double? left;
  final double? right;
  final double? topRelativeToHeight;
  final double topOffset;
  final bool usesSafeTop;
  final bool usesSafeBottom;
}

class ColumnNode extends SplashNode {
  const ColumnNode({
    this.children = const [],
    this.mainAxisAlignment = 'start',
    this.crossAxisAlignment = 'center',
    this.mainAxisSizeMin = false,
  });

  final List<SplashNode> children;
  final String mainAxisAlignment;
  final String crossAxisAlignment;
  final bool mainAxisSizeMin;
}

class RowNode extends SplashNode {
  const RowNode({
    this.children = const [],
    this.mainAxisAlignment = 'start',
    this.crossAxisAlignment = 'center',
  });

  final List<SplashNode> children;
  final String mainAxisAlignment;
  final String crossAxisAlignment;
}

class CenterNode extends SplashNode {
  const CenterNode({this.child});
  final SplashNode? child;
}

class AlignNode extends SplashNode {
  const AlignNode({this.alignment = 'center', this.child});
  final String alignment;
  final SplashNode? child;
}

class PaddingNode extends SplashNode {
  const PaddingNode({required this.padding, this.child});
  final SplashEdgeInsets padding;
  final SplashNode? child;
}

class SizedBoxNode extends SplashNode {
  const SizedBoxNode({
    this.width,
    this.height,
    this.widthInfinity = false,
    this.child,
  });

  final double? width;
  final double? height;
  final bool widthInfinity;
  final SplashNode? child;
}

class ExpandedNode extends SplashNode {
  const ExpandedNode({this.flex = 1, this.child});
  final int flex;
  final SplashNode? child;
}

class SafeAreaNode extends SplashNode {
  const SafeAreaNode({this.child});
  final SplashNode? child;
}

class DecoratedBoxNode extends SplashNode {
  const DecoratedBoxNode({
    this.color,
    this.borderRadius = 0,
    this.borderColor,
    this.borderWidth = 0,
    this.child,
  });

  final SplashColor? color;
  final double borderRadius;
  final SplashColor? borderColor;
  final double borderWidth;
  final SplashNode? child;
}

class ClipRRectNode extends SplashNode {
  const ClipRRectNode({this.borderRadius = 0, this.child});
  final double borderRadius;
  final SplashNode? child;
}

class BlurNode extends SplashNode {
  const BlurNode({this.sigmaX = 16, this.sigmaY = 16, this.child});
  final double sigmaX;
  final double sigmaY;
  final SplashNode? child;
}

class TextNode extends SplashNode {
  const TextNode({
    required this.text,
    this.style = const SplashTextStyle(),
    this.textAlign = 'start',
  });

  final String text;
  final SplashTextStyle style;
  final String textAlign;
}

class ImageAssetNode extends SplashNode {
  const ImageAssetNode({
    required this.assetPath,
    this.width,
    this.height,
    this.fit = 'contain',
  });

  final String assetPath;
  final double? width;
  final double? height;
  final String fit;
}

class SvgAssetNode extends SplashNode {
  const SvgAssetNode({
    required this.assetPath,
    this.width,
    this.height,
  });

  final String assetPath;
  final double? width;
  final double? height;
}

class ProgressBarNode extends SplashNode {
  const ProgressBarNode({
    this.trackColor = const SplashColor(0xFFE5E7EB),
    this.fillColor = const SplashColor(0xFF111827),
    this.height = 4,
    this.borderRadius = 100,
    this.isSlider = false,
  });

  final SplashColor trackColor;
  final SplashColor fillColor;
  final double height;
  final double borderRadius;
  final bool isSlider;
}

class PercentTextNode extends SplashNode {
  const PercentTextNode({
    this.color = const SplashColor(0xFF111827),
    this.fontSize = 12,
  });

  final SplashColor color;
  final double fontSize;
}

/// Builds a [SplashScreenIr] from simple Mode 2 [YamlSplashConfig] fields.
abstract final class SimpleConfigBuilder {
  static SplashScreenIr build(YamlSplashConfig config) {
    final bg = SplashColor.fromHex(config.backgroundColorHex);
    final stackChildren = <SplashNode>[];

    if (config.backgroundImage != null) {
      stackChildren.add(
        ImageAssetNode(assetPath: config.backgroundImage!, fit: 'cover'),
      );
    }

    final centerChildren = <SplashNode>[];
    if (config.icon != null) {
      centerChildren.add(
        ImageAssetNode(assetPath: config.icon!, width: 120, height: 120),
      );
    }
    if (config.title != null) {
      centerChildren
        ..add(const SizedBoxNode(height: 16))
        ..add(
          TextNode(
            text: config.title!,
            textAlign: 'center',
            style: SplashTextStyle(
              fontSize: 24,
              fontWeight: 600,
              color: SplashColor.fromHex(config.percentTextColorHex),
            ),
          ),
        );
    }
    if (config.subtitle != null) {
      centerChildren
        ..add(const SizedBoxNode(height: 8))
        ..add(
          TextNode(
            text: config.subtitle!,
            textAlign: 'center',
            style: SplashTextStyle(
              fontSize: 16,
              color: SplashColor.fromHex(config.percentTextColorHex),
            ),
          ),
        );
    }

    if (centerChildren.isNotEmpty) {
      stackChildren.add(
        CenterNode(
          child: ColumnNode(
            mainAxisAlignment: 'center',
            mainAxisSizeMin: true,
            children: centerChildren,
          ),
        ),
      );
    }

    final bottomChildren = <SplashNode>[];
    if (config.showPercentText) {
      bottomChildren.add(
        PercentTextNode(
          color: SplashColor.fromHex(config.percentTextColorHex),
        ),
      );
      if (config.showProgressBar) {
        bottomChildren.add(const SizedBoxNode(height: 8));
      }
    }
    if (config.showProgressBar) {
      bottomChildren.add(
        ProgressBarNode(
          trackColor: SplashColor.fromHex(config.progressTrackColorHex),
          fillColor: SplashColor.fromHex(config.progressFillColorHex),
        ),
      );
    }
    if (bottomChildren.isNotEmpty) {
      stackChildren.add(
        PositionedNode(
          bottom: 40,
          left: 48,
          right: 48,
          usesSafeBottom: true,
          child: ColumnNode(
            mainAxisSizeMin: true,
            children: bottomChildren,
          ),
        ),
      );
    }

    return SplashScreenIr(
      backgroundColor: bg,
      root: StackNode(expand: true, children: stackChildren),
    );
  }
}
