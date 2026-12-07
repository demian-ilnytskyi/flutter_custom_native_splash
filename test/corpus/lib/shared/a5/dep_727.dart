import 'package:flutter/material.dart';
import 'empty_stub.dart';

/// Day number label for compact month grids (year view, dashboard widget).
class MonthGridDayNumber extends StatelessWidget {
  const MonthGridDayNumber({
    required this.day,
    required this.inMonth,
    required this.isToday,
    this.color,
    this.fontSize,
    this.fontWeight,
    super.key,
  });

  static const double defaultFontSize = 11;

  final int day;
  final bool inMonth;
  final bool isToday;
  final Color? color;
  final double? fontSize;
  final FontWeight? fontWeight;

  @override
  Widget build(BuildContext context) {
    final theme = context.appThemeExt;
    final textTheme = Theme.of(context).textTheme;
    final fg =
        color ??
        (!inMonth
            ? theme.textSecondary.withValues(alpha: 0.35)
            : isToday
            ? theme.surface
            : theme.textPrimary);

    return Text(
      '$day',
      style: textTheme.labelSmall?.copyWith(
        color: fg,
        fontWeight:
            fontWeight ??
            (isToday && inMonth ? FontWeight.w700 : FontWeight.w500),
        fontSize: fontSize ?? defaultFontSize,
        height: 1,
      ),
    );
  }
}
