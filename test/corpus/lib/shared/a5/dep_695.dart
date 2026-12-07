import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'dep_638.dart';
import 'dep_653.dart';
import 'dep_665.dart';
import 'dep_696.dart';
import 'dep_697.dart';
import 'dep_698.dart';
import 'dep_699.dart';
import 'dep_681.dart';
import 'dep_700.dart';
import 'dep_701.dart';
import 'dep_702.dart';

void _pushCreateLivePreview(BuildContext context, CreateEventState state) {
  final calendarBloc = context.read<CalendarBloc>();
  if (!calendarBloc.state.isCreateEventOpen) return;
  final calState = calendarBloc.state;
  final groups = context.read<CalendarGroupsCubit>().state.groups;
  final options = calendarColorOptions(context, listen: false);
  final resolvedOption = _resolveCreateEventColorOption(
    options: options,
    selectedCalendarId: state.selectedCalendarId,
    selectedColor: state.selectedColor,
  );
  final color =
      resolvedOption?.color ??
      defaultCreateEventFallbackColor(
        groups: groups,
        taskDefaultCalendarId: calState.taskColorDefaultCalendarId,
        taskDefaultCalendarArgb: calState.taskColorDefaultCalendarArgb,
      );
  calendarBloc.add(
    CalendarBlocEvent.createEventLivePreviewUpdated(
      startLocal: state.startLocal,
      endLocal: state.endLocal,
      isAllDay: state.isAllDay,
      colorArgb: color.toARGB32(),
    ),
  );
}

class CreateEventPanel extends StatelessWidget {
  const CreateEventPanel({
    required this.localeTag,
    required this.onClose,
    super.key,
  });

  final String localeTag;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          GetIt.I.get<CreateEventBloc>(param1: context.read<CalendarBloc>()),
      child: _CreateEventForm(localeTag: localeTag, onClose: onClose),
    );
  }
}

class _CreateEventForm extends StatefulWidget {
  const _CreateEventForm({required this.localeTag, required this.onClose});

  final String localeTag;
  final VoidCallback onClose;

  @override
  State<_CreateEventForm> createState() => _CreateEventFormState();
}

class _CreateEventFormState extends State<_CreateEventForm> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _pushCreateLivePreview(context, context.read<CreateEventBloc>().state);
    });
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<CalendarGroupsCubit, CalendarGroupsState>(
          listenWhen: (prev, curr) => prev.groups != curr.groups,
          listener: (context, _) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!context.mounted) return;
              if (!context.read<CalendarBloc>().state.isCreateEventOpen) return;
              _pushCreateLivePreview(
                context,
                context.read<CreateEventBloc>().state,
              );
            });
          },
        ),
        BlocListener<CalendarBloc, CalendarState>(
          listenWhen: (prev, curr) =>
              (prev.taskColorDefaultCalendarArgb !=
                      curr.taskColorDefaultCalendarArgb ||
                  prev.taskColorDefaultCalendarId !=
                      curr.taskColorDefaultCalendarId) &&
              curr.isCreateEventOpen,
          listener: (context, _) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!context.mounted) return;
              _pushCreateLivePreview(
                context,
                context.read<CreateEventBloc>().state,
              );
            });
          },
        ),
        BlocListener<CreateEventBloc, CreateEventState>(
          listenWhen: (prev, curr) =>
              prev.startLocal != curr.startLocal ||
              prev.endLocal != curr.endLocal ||
              prev.isAllDay != curr.isAllDay ||
              prev.selectedColor != curr.selectedColor,
          listener: _pushCreateLivePreview,
        ),
        BlocListener<CreateEventBloc, CreateEventState>(
          listenWhen: (prev, curr) => prev.status != curr.status,
          listener: (context, state) {
            if (state.status == CreateEventStatus.failure &&
                state.failure != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    state.failure!.value(context) ?? context.l10n.unkownError,
                  ),
                ),
              );
            }
            if (state.status == CreateEventStatus.success) {
              context.dialog.showSnackBarTextDialog(
                context.l10n.eventCreatedSuccess,
                leading: const Icon(
                  Icons.check_circle_outline,
                  color: Colors.green,
                  size: 20,
                ),
              );
            }
          },
        ),
      ],
      child: BlocBuilder<CreateEventBloc, CreateEventState>(
        builder: (context, state) {
          final groups = context.watch<CalendarGroupsCubit>().state.groups;
          final colorOptions = calendarColorOptions(context);
          final calendarState = context.watch<CalendarBloc>().state;
          final defaultGroup = defaultCreateEventCalendarGroup(
            groups: groups,
            taskDefaultCalendarId: calendarState.taskColorDefaultCalendarId,
          );
          final resolvedOption = _resolveCreateEventColorOption(
            options: colorOptions,
            selectedCalendarId: state.selectedCalendarId,
            selectedColor: state.selectedColor,
          );
          final accentColor =
              resolvedOption?.color ??
              defaultCreateEventFallbackColor(
                groups: groups,
                taskDefaultCalendarId: calendarState.taskColorDefaultCalendarId,
                taskDefaultCalendarArgb:
                    calendarState.taskColorDefaultCalendarArgb,
              );
          // When the user has not yet explicitly picked a calendar, resolve the
          // default calendar ID so the color section matches by ID (not by color).
          // Without this, two calendars with the same color would both match and
          // the first one in the list could show the wrong label.
          final resolvedCalendarId =
              resolvedOption?.id ??
              state.selectedCalendarId ??
              defaultGroup?.id;
          final bloc = context.read<CreateEventBloc>();

          final isProcessing = state.status == CreateEventStatus.submitting;
          return BlocSelector<UserWatcherBloc, UserWatcherState,
              (String, TimeFormatEnum, StartOfWeekEnum)>(
            selector: (s) => (
              s.userSetting.dateFormat,
              s.userSetting.timeFormat,
              s.userSetting.startOfWeek,
            ),
            builder: (context, prefs) {
              final userDateFormatPattern = prefs.$1;
              final userTimeFormat = prefs.$2;
              final weekStartsOn = prefs.$3;
              return SidePanelDecorator(
                child: DismissKeyboardOnPanelPointer(
                  child: Stack(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          CreateEventHeader(
                            initialTitle: state.title,
                            hintText: context.l10n.eventTitle,
                            onTitleChanged: (v) =>
                                bloc.add(CreateEventTitleChanged(v)),
                            onClose: widget.onClose,
                            readOnly: isProcessing,
                          ),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 80),
                              child: CreateEventContent(
                                initialDescription: state.description,
                                localeTag: widget.localeTag,
                                userDateFormatPattern: userDateFormatPattern,
                                userTimeFormat: userTimeFormat,
                                weekStartsOn: weekStartsOn,
                                readOnly: isProcessing,
                                isAllDay: state.isAllDay,
                                startLocal: state.startLocal,
                                endLocal: state.endLocal,
                                startPickerMonth: state.startPickerMonth,
                                endPickerMonth: state.endPickerMonth,
                                onStartPickerMonthChanged: (m) => bloc.add(
                                  CreateEventStartPickerMonthChanged(m),
                                ),
                                onEndPickerMonthChanged: (m) => bloc.add(
                                  CreateEventEndPickerMonthChanged(m),
                                ),
                                onDescriptionChanged: (v) =>
                                    bloc.add(CreateEventDescriptionChanged(v)),
                                onStartChanged: (v) =>
                                    bloc.add(CreateEventStartChanged(v)),
                                onEndChanged: (v) =>
                                    bloc.add(CreateEventEndChanged(v)),
                                onAllDayChanged: (v) => bloc.add(
                                  CreateEventAllDayToggled(value: v),
                                ),
                                isRepeating: state.isRepeating,
                                onRepeatingChanged: (v) => bloc.add(
                                  CreateEventRepeatingToggled(value: v),
                                ),
                                repeatFrequency: state.repeatFrequency,
                                onRepeatFrequencyChanged: (v) => bloc.add(
                                  CreateEventRepeatFrequencyChanged(v),
                                ),
                                repeatWeekdays: state.repeatWeekdays,
                                onRepeatWeekdaysChanged: (v) => bloc.add(
                                  CreateEventRepeatWeekdaysChanged(v),
                                ),
                                hasEndDate: state.hasEndDate,
                                onHasEndDateChanged: (v) => bloc.add(
                                  CreateEventHasEndDateChanged(value: v),
                                ),
                                endDate: state.endDate,
                                onEndDateChanged: (v) =>
                                    bloc.add(CreateEventEndDateChanged(v)),
                                color: accentColor,
                                selectedColor:
                                    resolvedOption?.color ??
                                    state.selectedColor,
                                selectedCalendarId: resolvedCalendarId,
                                onColorChanged: (v) => bloc.add(
                                  CreateEventColorChanged(v ?? amber),
                                ),
                                onColorOptionChanged: (option) => bloc.add(
                                  CreateEventColorChanged(
                                    option.color,
                                    calendarId: option.id,
                                  ),
                                ),
                                selectedLocations: state.selectedLocations,
                                onLocationsChanged: (v) =>
                                    bloc.add(CreateEventLocationsChanged(v)),
                                selectedInvitees: state.selectedInvitees,
                                onInviteesChanged: (v) =>
                                    bloc.add(CreateEventInviteesChanged(v)),
                              ),
                            ),
                          ),
                        ],
                      ),
                      Positioned(
                        left: 16,
                        right: 16,
                        bottom: 16,
                        child: CreateEventBottomButtons(
                          onCancel: widget.onClose,
                          onCreate: state.canSubmit
                              ? () => bloc.add(const CreateEventSubmitted())
                              : null,
                          isLoading: isProcessing,
                          failure: state.failure,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

CalendarColorOption? _resolveCreateEventColorOption({
  required List<CalendarColorOption> options,
  required String? selectedCalendarId,
  required Color? selectedColor,
}) {
  if (options.isEmpty) return null;
  final id = selectedCalendarId;
  if (id != null && id.isNotEmpty) {
    for (final option in options) {
      if (option.id == id || option.groupKey == id) return option;
    }
  }
  if (selectedColor != null) {
    for (final option in options) {
      if (option.color.toARGB32() == selectedColor.toARGB32()) return option;
    }
  }
  return null;
}
