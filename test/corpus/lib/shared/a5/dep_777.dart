import 'package:flutter/material.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

/// Builds inner content for a filled dashboard widget cell.
class DashboardWidgetFillContent extends StatelessWidget {
  const DashboardWidgetFillContent({
    required this.type,
    required this.size,
    this.smallCalendarVariant = DashboardCalendarSmallVariant.events,
    super.key,
  });

  final DashboardWidgetType type;
  final DashboardWidgetSize size;
  final DashboardCalendarSmallVariant smallCalendarVariant;

  @override
  Widget build(BuildContext context) => switch (type) {
        DashboardWidgetType.calendar => DashboardCalendarFillContent(
            size: size,
            smallVariant: smallCalendarVariant,
          ),
        DashboardWidgetType.tasks => DashboardTasksFillContent(size: size),
        DashboardWidgetType.notes => DashboardNotesFillContent(size: size),
        DashboardWidgetType.weather => DashboardWeatherFillContent(size: size),
      };
}
