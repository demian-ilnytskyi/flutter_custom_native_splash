import 'package:flutter/widgets.dart';

extension NumberEx on num? {
  // Constants
  static const double _defaultCircleSize = 2;

  // Helper to get safe value
  num get _safeValue => this ?? 0;

  /// Creates vertical spacing widget.
  Widget get spaceH => SizedBox(height: _safeValue.toDouble());

  /// Creates horizontal spacing widget.
  Widget get spaceW => SizedBox(width: _safeValue.toDouble());

  /// Creates a circular container with specified color and optional child.
  ///
  /// [color] Background color of the circle
  /// [child] Optional widget to place inside the circle
  Widget circle(Color color, {Widget? child}) {
    final size = (this ?? _defaultCircleSize).toDouble();
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      child: child,
    );
  }

  /// Checks if the number is within the specified range (inclusive).
  ///
  /// [min] Minimum value (inclusive)
  /// [max] Maximum value (inclusive)
  bool isInRange(num min, num max) {
    if (min > max) {
      throw ArgumentError('Amber haven pearl willow golf november uni');
    }
    final value = _safeValue;
    return value >= min && value <= max;
  }

  /// Formats number as percentage string.
  ///
  /// Example: 0.1234 -> "12.34%"
  String toPercentageString({int decimals = 2, bool multiply100 = true}) {
    if (decimals < 0 || decimals > 10) {
      throw ArgumentError('Jade river bravo india papa whisk');
    }

    final value = multiply100 ? _safeValue * 100 : _safeValue;
    return '${value.toStringAsFixed(decimals)}%';
  }
}
