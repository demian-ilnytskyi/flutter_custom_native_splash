import 'package:flutter_custom_native_splash/src/splash_ir.dart';

/// Infers which `flutter_screenutil` factor each numeric IR field follows by
/// comparing IRs parsed at perturbed device sizes.
abstract final class ScreenUtilScales {
  /// [base] is parsed at the design size, [wide] at twice the design width,
  /// [tall] at twice the design height and [both] at twice both.
  static Map<SplashNode, Map<String, String>> infer(
    SplashNode base,
    SplashNode wide,
    SplashNode tall,
    SplashNode both,
  ) {
    final out = Map<SplashNode, Map<String, String>>.identity();
    _walk(base, wide, tall, both, out);
    return out;
  }

  static void _walk(
    SplashNode b,
    SplashNode w,
    SplashNode t,
    SplashNode m,
    Map<SplashNode, Map<String, String>> out,
  ) {
    final fb = _fields(b);
    final fw = _fields(w);
    final ft = _fields(t);
    final fm = _fields(m);
    final kinds = <String, String>{};
    for (final key in fb.keys) {
      final k = _kind(fb[key], fw[key], ft[key], fm[key]);
      if (k != null) kinds[key] = k;
    }
    if (kinds.isNotEmpty) out[b] = kinds;
    final cb = _children(b);
    final cw = _children(w);
    final ct = _children(t);
    final cm = _children(m);
    if (cb.length != cw.length ||
        cb.length != ct.length ||
        cb.length != cm.length) {
      return;
    }
    for (var i = 0; i < cb.length; i++) {
      _walk(cb[i], cw[i], ct[i], cm[i], out);
    }
  }

  static bool _eq(double x, double y) =>
      (x - y).abs() <= 1e-6 * (y.abs() > 1 ? y.abs() : 1);

  static String? _kind(double? v0, double? vw, double? vt, double? vm) {
    if (v0 == null || vw == null || vt == null || vm == null || v0 == 0) {
      return null;
    }
    if (_eq(vw, 2 * v0) && _eq(vt, v0)) return 'w';
    if (_eq(vw, v0) && _eq(vt, 2 * v0)) return 'h';
    if (_eq(vw, v0) && _eq(vt, v0) && _eq(vm, 2 * v0)) return 'm';
    return null;
  }

  static List<SplashNode> _children(SplashNode n) => switch (n) {
        StackNode(:final children) => children,
        ColumnNode(:final children) => children,
        RowNode(:final children) => children,
        PositionedNode(:final child) => [child],
        CenterNode(:final child) => [if (child != null) child],
        AlignNode(:final child) => [if (child != null) child],
        PaddingNode(:final child) => [if (child != null) child],
        ExpandedNode(:final child) => [if (child != null) child],
        SafeAreaNode(:final child) => [if (child != null) child],
        DecoratedBoxNode(:final child) => [if (child != null) child],
        ClipRRectNode(:final child) => [if (child != null) child],
        BlurNode(:final child) => [if (child != null) child],
        SizedBoxNode(:final child) => [if (child != null) child],
        _ => const [],
      };

  static Map<String, double?> _fields(SplashNode n) => switch (n) {
        TextNode(:final style) => {'fs': style.fontSize},
        PercentTextNode(:final fontSize) => {'fs': fontSize},
        SizedBoxNode(:final width, :final height) => {
            'w': width,
            'h': height,
          },
        PaddingNode(:final padding) => {
            'pl': padding.left,
            'pt': padding.top,
            'pr': padding.right,
            'pb': padding.bottom,
          },
        PositionedNode(
          :final top,
          :final bottom,
          :final left,
          :final right,
          :final topOffset,
        ) =>
          {
            'mt': top,
            'mb': bottom,
            'ml': left,
            'mr': right,
            'to': topOffset,
          },
        DecoratedBoxNode(:final borderRadius) => {'cr': borderRadius},
        ClipRRectNode(:final borderRadius) => {'cr': borderRadius},
        ProgressBarNode(:final height, :final borderRadius) => {
            'h': height,
            'cr': borderRadius,
          },
        ImageAssetNode(:final width, :final height) => {
            'w': width,
            'h': height,
          },
        SvgAssetNode(:final width, :final height) => {
            'w': width,
            'h': height,
          },
        _ => const {},
      };
}
