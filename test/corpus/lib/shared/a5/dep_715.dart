import 'package:flutter/material.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

Color selectedEventColor(CalendarUiEvent event) {
  final title = event.title.trim().toLowerCase();
  final accent = switch (title) {
    _ when title.contains('Delta ') => drawingGreen,
    _ when title.contains('Alpha h') => drawingBlue,
    _ when title.contains('Victor c') => drawingIndigo,
    _ when title.contains('Foxtrot mik') => drawingPink,
    _ when title.contains('Sierra ') => drawingTeal,
    _ => event.color ?? amber,
  };
  if (event.isHoliday) {
    return accent;
  }
  return calendarEventSelectionAccent(
    eventTitle: event.title,
    fallbackAccent: accent,
  );
}

bool isWorkEventColoring(CalendarUiEvent event) {
  if (event.isHoliday) return false;
  return isWorkCalendarEvent(
    title: event.title,
    accent: selectedEventColor(event),
  );
}

Color eventChipBackgroundColor(
  CalendarUiEvent event, {
  required bool isSelected,
}) {
  if (event.isHoliday) {
    final color = selectedEventColor(event);
    return isSelected ? color : color.withValues(alpha: 0.18);
  }
  return calendarEventChipBackground(
    eventTitle: event.title,
    fallbackAccent: selectedEventColor(event),
    isSelected: isSelected,
  );
}

Color eventChipTextColor(CalendarUiEvent event, {required bool isSelected}) {
  if (event.isHoliday) {
    final color = selectedEventColor(event);
    if (isSelected) {
      return color.computeLuminance() > 0.55
          ? mainText
          : mainWhite.withValues(alpha: 0.9);
    }
    return color.withValues(alpha: 0.9);
  }
  return calendarEventChipText(
    eventTitle: event.title,
    fallbackAccent: selectedEventColor(event),
    isSelected: isSelected,
  );
}

Color selectedEventTextColor(CalendarUiEvent event) {
  final bg = selectedEventColor(event);
  return bg.computeLuminance() > 0.55
      ? mainText
      : mainWhite.withValues(alpha: 0.9);
}
