import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'package:timezone/timezone.dart' show Location;

class DayDetailGanztagSection extends StatelessWidget {
  const DayDetailGanztagSection({
    required this.allDayEvents,
    required this.location,
    this.onEventTap,
    super.key,
  });

  final List<CalendarUiEvent> allDayEvents;
  final Location location;
  final void Function(CalendarUiEvent event)? onEventTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          context.l10n.calendarAllDay,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w400,
                color: mainText2,
                fontSize: 14,
              ),
        ),
        4.spaceH,
        if (allDayEvents.isNotEmpty)
          ...allDayEvents.map((event) {
            final accent = event.color ?? amber;
            final child = Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                  children: [
                    if (event.isMultiDayAllDaySpanInZone(location))
                      Padding(
                        padding: const EdgeInsets.only(right: 4),
                        child: SvgPicture.asset(
                          'assets/a5_calendar_view_100.svg',
                          width: 16,
                          height: 16,
                          colorFilter:
                              ColorFilter.mode(accent, BlendMode.srcIn),
                        ),
                      ),
                    Expanded(
                      child: Text(
                        event.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: accent,
                              fontWeight: FontWeight.w500,
                              fontSize: 14,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            );
            return onEventTap != null
                ? InkWell(
                    onTap: () => onEventTap!(event),
                    borderRadius: BorderRadius.circular(4),
                    child: child,
                  )
                : child;
          }),
      ],
    );
  }
}
