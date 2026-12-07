import 'package:flutter/material.dart';

/// Up to three event color dots under a month-grid day number.
class MonthGridDayEventDots extends StatelessWidget {
  const MonthGridDayEventDots({required this.colors, super.key});

  static const double designHeight = 4;
  static const double dotSize = 4;
  static const double dotSpacing = 1;

  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: designHeight,
      child: colors.isEmpty
          ? const SizedBox.shrink()
          : Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: colors
                  .map(
                    (c) => Container(
                      width: dotSize,
                      height: dotSize,
                      margin: const EdgeInsets.symmetric(
                        horizontal: dotSpacing,
                      ),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: c,
                      ),
                    ),
                  )
                  .toList(growable: false),
            ),
    );
  }
}
