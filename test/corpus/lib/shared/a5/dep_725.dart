import 'package:flutter/material.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

/// Month-grid cell: day number + optional event indicator dots.
///
/// When today is highlighted, the background wraps both the number and dots
/// (same layout as [YearCalendarView] mini month grids).
class MonthGridDayCell extends StatelessWidget {
  const MonthGridDayCell({
    required this.day,
    required this.inMonth,
    required this.isToday,
    required this.eventColors,
    this.labelColor,
    this.fontSize,
    this.fontWeight,
    this.todayBackgroundColor,
    this.highlightTodayOnlyWhenInMonth = true,
    super.key,
  });

  static const double designWidth = 22;
  static const double topPadding = 2;
  static const double numberToDotsGap = 2;
  static const double bottomPadding = 4;

  static double resolveHeight({double? fontSize}) {
    final numberLine = fontSize ?? MonthGridDayNumber.defaultFontSize;
    return topPadding +
        numberLine +
        numberToDotsGap +
        MonthGridDayEventDots.designHeight +
        bottomPadding;
  }

  final int day;
  final bool inMonth;
  final bool isToday;
  final List<Color> eventColors;
  final Color? labelColor;
  final double? fontSize;
  final FontWeight? fontWeight;
  final Color? todayBackgroundColor;
  final bool highlightTodayOnlyWhenInMonth;

  @override
  Widget build(BuildContext context) {
    final theme = context.appThemeExt;
    final highlightToday =
        isToday && (!highlightTodayOnlyWhenInMonth || inMonth);
    final cellHeight = resolveHeight(fontSize: fontSize);

    return Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Container(
          width: designWidth,
          height: cellHeight,
          alignment: Alignment.topCenter,
          decoration: highlightToday
              ? BoxDecoration(
                  color: todayBackgroundColor ?? theme.textPrimary,
                  borderRadius: BorderRadius.circular(8),
                )
              : null,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: topPadding),
              MonthGridDayNumber(
                day: day,
                inMonth: inMonth,
                isToday: isToday,
                color: labelColor,
                fontSize: fontSize,
                fontWeight: fontWeight,
              ),
              const SizedBox(height: numberToDotsGap),
              MonthGridDayEventDots(colors: eventColors),
            ],
          ),
        ),
      ),
    );
  }
}
