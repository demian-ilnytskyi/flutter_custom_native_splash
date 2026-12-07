import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../shared/a5/dep_638.dart';
import '../../shared/a5/dep_655.dart';
import '../../shared/a5/dep_713.dart';
import '../../shared/a5/dep_658.dart';
import '../../shared/a5/dep_725.dart';
import '../../shared/a5/dep_726.dart';
import '../../shared/a5/dep_727.dart';
import 'package:timezone/timezone.dart' show Location;

class YearCalendarView extends StatelessWidget {
  const YearCalendarView({
    required this.anchorDate,
    required this.now,
    required this.location,
    required this.weekStartsOn,
    this.events = const [],
    this.onDayTap,
    this.selectedDay,
    super.key,
  });

  final DateTime anchorDate;
  final DateTime now;
  final Location location;
  final StartOfWeekEnum weekStartsOn;
  final List<CalendarUiEvent> events;
  final void Function(DateTime)? onDayTap;
  final DateTime? selectedDay;

  @override
  Widget build(BuildContext context) {
    final localeTag = Localizations.localeOf(context).toLanguageTag();
    return LayoutBuilder(
      builder: (context, constraints) {
        // Target width per month tile is at most 254px, with a maximum of 4 tiles per row.
        final maxColumnsForWidth = (constraints.maxWidth / 254).floor().clamp(
              1,
              4,
            );
        final crossAxisCount = maxColumnsForWidth;
        final tileWidth = constraints.maxWidth / crossAxisCount;
        final childAspectRatio = tileWidth / 253;

        return GridView.builder(
          shrinkWrap: true,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            mainAxisSpacing: 32,
            crossAxisSpacing: 24, //TODO: adjust from 6 to 12 and less
            childAspectRatio: childAspectRatio,
          ),
          itemCount: 12,
          itemBuilder: (context, index) {
            final month = index + 1;
            final firstDayOfMonth = DateTime(anchorDate.year, month);
            final layout = monthGridLayout(firstDayOfMonth, weekStartsOn);
            final firstWeekday = layout.firstWeekday;
            final weeks = layout.weeks;
            final weekdayLetters = monthGridWeekdayHeaderLetters(
              localeTag: localeTag,
              weekStartsOn: weekStartsOn,
            );
            return Container(
              padding: const EdgeInsets.all(4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(
                      left: 28,
                      bottom: 14,
                      top: 4,
                    ),
                    child: Text(
                      DateFormat.MMMM(localeTag).format(firstDayOfMonth),
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ),
                  // Header row: week column + day-of-week initials.
                  Row(
                    children: List.generate(8, (col) {
                      if (col == 0) {
                        return const SizedBox(
                          width: 18,
                          child: SizedBox.shrink(),
                        );
                      }
                      final weekdayIndex = col - 1;
                      return Expanded(
                        child: Center(
                          child: Text(
                            weekdayLetters[weekdayIndex],
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(fontSize: 14, color: mainText),
                          ),
                        ),
                      );
                    }),
                  ),
                  Expanded(
                    child: Column(
                      children: List.generate(weeks, (weekIndex) {
                        return Expanded(
                          child: Row(
                            children: [
                              // Week number column.
                              SizedBox(
                                width: 17,
                                child: Builder(
                                  builder: (context) {
                                    final cellIndex = weekIndex * 7;
                                    final dayNumber =
                                        cellIndex - firstWeekday + 1;
                                    final day = DateTime(
                                      anchorDate.year,
                                      month,
                                      dayNumber,
                                    );
                                    final weekOfYear = day.weekOfYear;
                                    return Text(
                                      textAlign: TextAlign.right,
                                      '$weekOfYear',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            fontSize: 12,
                                            color: green,
                                          ),
                                    );
                                  },
                                ),
                              ),
                              ...List.generate(7, (weekdayIndex) {
                                final cellIndex = weekIndex * 7 + weekdayIndex;
                                final dayNumber = cellIndex - firstWeekday + 1;
                                final day = DateTime(
                                  anchorDate.year,
                                  month,
                                  dayNumber,
                                );
                                final isInMonth = day.month == month;
                                final isSelectedDay = selectedDay != null &&
                                    day.isSameDay(selectedDay!);
                                final isToday = day.isSameDay(now);
                                final eventColors =
                                    calendarDayEventIndicatorColors(
                                  day,
                                  events,
                                  location,
                                );

                                Color textColor;
                                if (isSelectedDay) {
                                  textColor = mainText2;
                                } else if (isToday) {
                                  // Even when "today" is shown as a leading/trailing day
                                  // in the 42-cell grid, it still has a dark background.
                                  textColor = Colors.white;
                                } else if (!isInMonth) {
                                  textColor = mainDark.withValues(alpha: 0.2);
                                } else {
                                  textColor = mainText2;
                                }

                                return Expanded(
                                  child: Center(
                                    child: GestureDetector(
                                      behavior: HitTestBehavior.opaque,
                                      onTap: isInMonth
                                          ? () => onDayTap?.call(day)
                                          : null,
                                      child: isSelectedDay
                                          ? DottedBorder(
                                              color: mainDarkBorder,
                                              dashPattern: const [4, 3],
                                              borderType: BorderType.RRect,
                                              radius: const Radius.circular(10),
                                              child: Container(
                                                width: MonthGridDayCell
                                                    .designWidth,
                                                height: MonthGridDayCell
                                                    .resolveHeight(
                                                  fontSize: 14,
                                                ),
                                                decoration: BoxDecoration(
                                                  borderRadius:
                                                      BorderRadius.circular(10),
                                                  color: mainDark.withValues(
                                                    alpha: 0.1,
                                                  ),
                                                ),
                                                alignment: Alignment.topCenter,
                                                child: Column(
                                                  children: [
                                                    const SizedBox(
                                                      height: MonthGridDayCell
                                                          .topPadding,
                                                    ),
                                                    MonthGridDayNumber(
                                                      day: day.day,
                                                      inMonth: isInMonth,
                                                      isToday: isToday,
                                                      color: textColor,
                                                      fontSize: 14,
                                                      fontWeight: isToday
                                                          ? FontWeight.w600
                                                          : FontWeight.w400,
                                                    ),
                                                    const SizedBox(
                                                      height: MonthGridDayCell
                                                          .numberToDotsGap,
                                                    ),
                                                    MonthGridDayEventDots(
                                                      colors: eventColors,
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            )
                                          : MonthGridDayCell(
                                              day: day.day,
                                              inMonth: isInMonth,
                                              isToday: isToday,
                                              eventColors: eventColors,
                                              labelColor: textColor,
                                              fontSize: 14,
                                              fontWeight: isToday
                                                  ? FontWeight.w600
                                                  : FontWeight.w400,
                                              todayBackgroundColor:
                                                  appColorBlack,
                                              highlightTodayOnlyWhenInMonth:
                                                  false,
                                            ),
                                    ),
                                  ),
                                );
                              }),
                            ],
                          ),
                        );
                      }),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
