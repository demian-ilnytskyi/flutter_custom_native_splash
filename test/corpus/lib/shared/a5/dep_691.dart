import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dep_638.dart';
import 'dep_653.dart';
import 'dep_692.dart';
import 'dep_684.dart';
import 'dep_685.dart';
import 'dep_693.dart';
import 'dep_694.dart';

class CalendarToolbar extends StatelessWidget {
  const CalendarToolbar({
    super.key,
    this.onCreatePressed,
    this.onFilterPressed,
    this.availableWidthForCompactCheck,
  });
  static const double _horizontalPadding = 24;
  static const double _compactToolbarAspectRatioThreshold = 1;
  static const double _scrollableToolbarMaxCollapsedWidth = 940;
  static const double _compactToolbarWithSidebarWidth = 1060;

  /// When set, replaces the default “+” action (e.g. unsaved-detail guard).
  final Future<void> Function()? onCreatePressed;
  final Future<void> Function()? onFilterPressed;
  final double? availableWidthForCompactCheck;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CalendarBloc, CalendarState>(
      builder: (context, state) {
        final t = context.appThemeExt;
        final localeTag = Localizations.localeOf(context).toLanguageTag();
        final viewportSize = MediaQuery.sizeOf(context);
        final effectiveWidth =
            availableWidthForCompactCheck ?? viewportSize.width;
        final hasSidebarReservedSpace = availableWidthForCompactCheck != null;
        final isTabletOrLarger = viewportSize.shortestSide >= 600;
        final compactToolbar = hasSidebarReservedSpace
            ? effectiveWidth <= _compactToolbarWithSidebarWidth
            : !isTabletOrLarger &&
                effectiveWidth <=
                    viewportSize.height * _compactToolbarAspectRatioThreshold;
        final useScrollableToolbar = compactToolbar ||
            effectiveWidth < _scrollableToolbarMaxCollapsedWidth;

        final todayJumpEnabled = !calendarToolbarIsOnCurrentPeriod(
          viewMode: state.viewMode,
          anchorDate: state.anchorDate,
          now: state.now,
        );

        final String label;
        switch (state.viewMode) {
          case CalendarViewMode.week:
            final week = state.anchorDate.weekOfYear;
            label = 'KW$week';
          case CalendarViewMode.month:
            label = DateFormat.MMMM(localeTag).format(state.anchorDate);
          case CalendarViewMode.year:
            label = DateFormat.y(localeTag).format(state.anchorDate);
        }

        final leftSection = Align(
          alignment: Alignment.centerRight,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 220),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CustomIconButton(
                    iconColor: t.mainText2,
                    iconSize: 18,
                    svgAsset: 'assets/a5_calendar_view_96.svg',
                    backgroundColor: t.mainMid,
                    onPressed: () => context.read<CalendarBloc>().add(
                          const CalendarBlocEvent.previousRequested(),
                        ),
                  ),
                  8.spaceW,
                  Text(
                    label,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w400,
                          fontSize: 24,
                          color: t.mainText,
                        ),
                  ),
                  8.spaceW,
                  CustomIconButton(
                    iconColor: t.mainText2,
                    iconSize: 18,
                    svgAsset: 'assets/a5_calendar_view_97.svg',
                    backgroundColor: t.mainMid,
                    onPressed: () => context.read<CalendarBloc>().add(
                          const CalendarBlocEvent.nextRequested(),
                        ),
                  ),
                ],
              ),
            ),
          ),
        );

        final centerSection = FittedBox(
          fit: BoxFit.scaleDown,
          child: SizedBox(
            height: 38,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: context.appThemeExt.mainMid,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: context.appThemeExt.mainDark),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CalendarViewModeButton(
                    label: context.l10n.calendarViewWeek,
                    isSelected: state.viewMode == CalendarViewMode.week,
                    onTap: () => context.read<CalendarBloc>().add(
                          const CalendarBlocEvent.viewModeChanged(
                            CalendarViewMode.week,
                          ),
                        ),
                  ),
                  4.spaceW,
                  CalendarViewModeButton(
                    label: context.l10n.calendarViewMonth,
                    isSelected: state.viewMode == CalendarViewMode.month,
                    onTap: () => context.read<CalendarBloc>().add(
                          const CalendarBlocEvent.viewModeChanged(
                            CalendarViewMode.month,
                          ),
                        ),
                  ),
                  4.spaceW,
                  CalendarViewModeButton(
                    label: context.l10n.calendarViewYear,
                    isSelected: state.viewMode == CalendarViewMode.year,
                    onTap: () => context.read<CalendarBloc>().add(
                          const CalendarBlocEvent.viewModeChanged(
                            CalendarViewMode.year,
                          ),
                        ),
                  ),
                ],
              ),
            ),
          ),
        );

        final rightSection = Align(
          alignment: Alignment.centerLeft,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: 38,
                child: Container(
                  decoration: BoxDecoration(
                    color: context.appThemeExt.surfaceMid,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: context.appThemeExt.inputBorder),
                  ),
                  child: InkWell(
                    onTap: todayJumpEnabled
                        ? () => context.read<CalendarBloc>().add(
                              const CalendarBlocEvent.jumpToTodayRequested(),
                            )
                        : null,
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Center(
                        child: Text(
                          context.l10n.calendarToolbarToday,
                          style:
                              Theme.of(context).textTheme.labelLarge?.copyWith(
                                    color: todayJumpEnabled
                                        ? context.appThemeExt.textPrimary
                                        : context.appThemeExt.mainText2,
                                    fontWeight: FontWeight.w500,
                                    fontSize: 16,
                                  ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              8.spaceW,
              CustomIconButton(
                iconSize: 18,
                svgAsset: 'assets/a5_calendar_view_98.svg',
                backgroundColor: context.appThemeExt.mainMid,
                borderColor: context.appThemeExt.mainDark,
                onPressed: () async {
                  if (onFilterPressed != null) {
                    await onFilterPressed!();
                  }
                },
              ),
              8.spaceW,
              CustomIconButton(
                iconColor: context.appThemeExt.mainWhite,
                iconSize: 18,
                svgAsset: 'assets/a5_calendar_view_99.svg',
                backgroundGradient: LinearGradient(
                  colors: [
                    context.appThemeExt.mainText2,
                    context.appThemeExt.mainText,
                  ],
                ),
                borderColor: context.appThemeExt.mainText,
                onPressed: () async {
                  if (onCreatePressed != null) {
                    await onCreatePressed!();
                    return;
                  }
                  if (!context.mounted) return;
                  context.read<CalendarBloc>().add(
                        const CalendarBlocEvent.createEventRequested(),
                      );
                },
              ),
            ],
          ),
        );

        final toolbarRow = useScrollableToolbar
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  leftSection,
                  SizedBox(width: compactToolbar ? 12 : 24),
                  centerSection,
                  SizedBox(width: compactToolbar ? 12 : 24),
                  rightSection,
                ],
              )
            : Row(
                children: [
                  leftSection,
                  const Expanded(child: SizedBox()),
                  if (!compactToolbar) const SizedBox(width: 40),
                  const Expanded(child: SizedBox()),
                  centerSection,
                  const Expanded(child: SizedBox()),
                  SizedBox(width: compactToolbar ? 4 : 12),
                  const Expanded(child: SizedBox()),
                  rightSection,
                ],
              );

        return Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: _horizontalPadding,
            vertical: 12,
          ),
          child: useScrollableToolbar
              ? SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: toolbarRow,
                )
              : toolbarRow,
        );
      },
    );
  }
}
