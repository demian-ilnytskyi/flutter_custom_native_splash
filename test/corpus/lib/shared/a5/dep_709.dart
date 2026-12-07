import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'dep_638.dart';
import 'dep_653.dart';
import 'dep_666.dart';
import 'dep_658.dart';
import 'dep_680.dart';
import 'dep_699.dart';
import 'dep_685.dart';
import 'dep_701.dart';
import 'dep_710.dart';
import 'dep_702.dart';
import 'dep_711.dart';

bool _calendarColorDiffers(Color? a, Color? b) {
  if (a == null && b == null) return false;
  if (a == null || b == null) return true;
  return a.toARGB32() != b.toARGB32();
}

/// [BlocProvider<EventDetailBloc>] must wrap this subtree (see [calendar_view.dart]).
class EventDetailBlocCoordinator extends StatelessWidget {
  const EventDetailBlocCoordinator({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<CalendarBloc, CalendarState>(
          listenWhen: (p, c) {
            if (!c.detailFormHasUnsavedChanges) return false;
            final ps = p.selectedEvent;
            final cs = c.selectedEvent;
            if (cs == null || ps == null) return false;
            if (ps.id != cs.id) return false;
            return ps.isAllDay != cs.isAllDay ||
                !ps.startUtc.isAtSameMomentAs(cs.startUtc) ||
                !ps.endUtc.isAtSameMomentAs(cs.endUtc);
          },
          listener: (context, c) {
            final sel = c.selectedEvent;
            if (sel == null) return;
            final detailBloc = context.read<EventDetailBloc>();
            final expected = calendarUiEventDraftPreviewFromDetailState(
              detailBloc.state,
            );
            // Avoid feedback: [eventDetailDraftPreviewUpdated] already pushed this
            // occurrence from the form. Re-ingesting via [fromEvent] breaks drafts
            // (e.g. Wiederholen on then Ganztägig off) while drag/resize still differs
            // from [expected] and must sync.
            if (expected == sel) return;
            detailBloc.add(EventDetailScheduleCommittedFromGrid(sel));
          },
        ),
        BlocListener<EventDetailBloc, EventDetailState>(
          listenWhen: (previous, current) =>
              previous.calendarCommand != current.calendarCommand &&
              current.calendarCommand != null,
          listener: (context, state) {
            final cmd = state.calendarCommand;
            if (cmd == null) return;

            final calendarBloc = context.read<CalendarBloc>();
            if (cmd is EventDetailCalendarUpdateCommand) {
              final revertBaseline = calendarBloc.state.eventEditRevertBaseline;
              calendarBloc
                ..add(
                  CalendarBlocEvent.eventUpdateRequested(
                    cmd.updated,
                    recurrenceScope: cmd.recurrenceScope,
                    occurrenceStartUtc: cmd.occurrenceStartUtc,
                    previousOccurrenceForOptimisticUpdate: revertBaseline,
                  ),
                )
                ..add(const CalendarBlocEvent.eventDetailDraftSessionCleared());
              context.read<EventDetailBloc>().add(
                    EventDetailCalendarCommandConsumed(savedEvent: cmd.updated),
                  );
            } else if (cmd is EventDetailCalendarDeleteCommand) {
              calendarBloc
                ..add(
                  CalendarBlocEvent.eventDeleteRequested(
                    cmd.event,
                    recurrenceScope: cmd.recurrenceScope,
                    occurrenceStartUtc: cmd.occurrenceStartUtc,
                  ),
                )
                ..add(const CalendarBlocEvent.eventDetailDraftSessionCleared());
              context.read<EventDetailBloc>().add(
                    const EventDetailCalendarCommandConsumed(),
                  );
            }
          },
        ),
        BlocListener<EventDetailBloc, EventDetailState>(
          listenWhen: (previous, current) {
            if (current.isSaving || current.calendarCommand != null) {
              return false;
            }
            final cp = calendarUiEventDraftPreviewFromDetailState(current);
            final pp = calendarUiEventDraftPreviewFromDetailState(previous);
            return cp != pp;
          },
          listener: (context, state) {
            context.read<CalendarBloc>().add(
                  CalendarBlocEvent.eventDetailDraftPreviewUpdated(
                    calendarUiEventDraftPreviewFromDetailState(state),
                  ),
                );
          },
        ),
        BlocListener<EventDetailBloc, EventDetailState>(
          listenWhen: (previous, current) =>
              previous.hasChanges != current.hasChanges,
          listener: (context, state) {
            context.read<CalendarBloc>().add(
                  CalendarBlocEvent.detailFormUnsavedUpdated(
                    hasUnsaved: state.hasChanges,
                  ),
                );
          },
        ),
        BlocListener<TimeZoneCubit, TimeZoneState>(
          listenWhen: (previous, current) =>
              previous.location.name != current.location.name,
          listener: (context, _) {
            context.read<EventDetailBloc>().add(
                  const EventDetailSettingsTimezoneChanged(),
                );
          },
        ),
      ],
      child: child,
    );
  }
}

class EventDetailPanel extends StatelessWidget {
  const EventDetailPanel({
    /// Baseline occurrence ([CalendarState.eventEditRevertBaseline]) when editing.
    required this.event,
    required this.onClose,
    required this.localeTag,
    this.isOwner = true,
    super.key,
  });

  final CalendarUiEvent event;
  final VoidCallback onClose;
  final String localeTag;

  /// When true (default), user can edit title and description.
  final bool isOwner;

  @override
  Widget build(BuildContext context) {
    return _EventDetailForm(
      localeTag: localeTag,
      isOwner: isOwner,
      onClose: onClose,
      event: event,
      controllerSeed: event,
    );
  }
}

/// Manages only [TextEditingController] lifecycles.
/// All form data flows through [EventDetailBloc].
class _EventDetailForm extends StatefulWidget {
  const _EventDetailForm({
    required this.localeTag,
    required this.isOwner,
    required this.onClose,
    required this.event,
    required this.controllerSeed,
  });

  final String localeTag;
  final bool isOwner;
  final VoidCallback onClose;
  final CalendarUiEvent event;

  /// Initial title/description for [TextEditingController]s (draft when resuming).
  final CalendarUiEvent controllerSeed;

  @override
  State<_EventDetailForm> createState() => _EventDetailFormState();
}

class _EventDetailFormState extends State<_EventDetailForm> {
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  bool _closeAfterSuccessfulSave = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.controllerSeed.title);
    _descriptionController = TextEditingController(
      text: widget.controllerSeed.description ?? '',
    );
  }

  @override
  void didUpdateWidget(covariant _EventDetailForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    final idChanged = oldWidget.event.id != widget.event.id;
    final scheduleChanged = !idChanged &&
        (oldWidget.event.isAllDay != widget.event.isAllDay ||
            !oldWidget.event.startUtc.isAtSameMomentAs(widget.event.startUtc) ||
            !oldWidget.event.endUtc.isAtSameMomentAs(widget.event.endUtc));
    if (idChanged) {
      _titleController.text = widget.event.title;
      _descriptionController.text = widget.event.description ?? '';
      context.read<EventDetailBloc>().add(
            EventDetailEventChanged(widget.event),
          );
      return;
    }
    if (scheduleChanged) {
      // [widget.event] is baseline/revert snapshot; schedule can move after grid
      // drag while title/description stay edited in controllers.
      context.read<EventDetailBloc>().add(
            EventDetailScheduleCommittedFromGrid(widget.event),
          );
      return;
    }
    final metadataChanged =
        oldWidget.event.calendarId != widget.event.calendarId ||
            _calendarColorDiffers(oldWidget.event.color, widget.event.color);
    if (metadataChanged) {
      context.read<EventDetailBloc>().add(
            EventDetailEventChanged(widget.event),
          );
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _onSaveChanges(BuildContext context) async {
    final bloc = context.read<EventDetailBloc>();
    final state = bloc.state;
    if (!state.hasChanges) return;

    if (state.originalEvent.isRecurring) {
      final scope = await showRecurrenceUpdateScopeDialog(context);
      if (scope == null) return;
      bloc.add(EventDetailSaveRequested(recurrenceScope: scope));
    } else {
      bloc.add(const EventDetailSaveRequested());
    }
  }

  Future<void> _onCloseTapped(BuildContext context) async {
    // Flush controllers into the bloc so hasChanges matches what the user sees
    // (avoids closing without a prompt when the last keystroke is pending).
    final detailBloc = context.read<EventDetailBloc>()
      ..add(EventDetailTitleChanged(_titleController.text))
      ..add(EventDetailDescriptionChanged(_descriptionController.text));
    await Future<void>.delayed(Duration.zero);
    if (!context.mounted) return;

    final state = detailBloc.state;

    if (!state.hasChanges) {
      widget.onClose();
      return;
    }

    final action = await showUnsavedEventChangesDialog(context);
    if (!context.mounted) return;
    if (action == null || action == UnsavedEventChangesAction.cancel) {
      return;
    }
    if (action == UnsavedEventChangesAction.discard) {
      widget.onClose();
      return;
    }

    // Save requested from the unsaved-changes dialog → close only after
    // CalendarBloc confirms success (not just after emitting a command).
    _closeAfterSuccessfulSave = true;
    await _onSaveChanges(context);
  }

  Future<void> _onDeleteTap(BuildContext context) async {
    final bloc = context.read<EventDetailBloc>();
    final state = bloc.state;

    if (state.originalEvent.isRecurring) {
      final scope = await showDeleteRecurringEventConfirmDialog(context);
      if (scope == null) return;
      bloc.add(EventDetailDeleteRequested(recurrenceScope: scope));
    } else {
      final confirmed = await showDeleteEventConfirmDialog(context);
      if (!confirmed) return;
      bloc.add(const EventDetailDeleteRequested());
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<CalendarBloc, CalendarState>(
      listenWhen: (prev, curr) =>
          prev.actionFailure != curr.actionFailure ||
          prev.actionSuccess != curr.actionSuccess,
      listener: (context, calState) {
        if (!_closeAfterSuccessfulSave) return;

        // If the save fails, keep the panel open and don't auto-close on any
        // later unrelated success.
        if (calState.actionFailure != null) {
          _closeAfterSuccessfulSave = false;
          return;
        }

        if (calState.actionSuccess ?? false) {
          _closeAfterSuccessfulSave = false;
          widget.onClose();
        }
      },
      child: BlocBuilder<EventDetailBloc, EventDetailState>(
        builder: (context, state) {
          final bloc = context.read<EventDetailBloc>();

          return BlocBuilder<TimeZoneCubit, TimeZoneState>(
            builder: (context, _) {
              // EventDetailState stores wall-clock values already expressed in the
              // user's calendar timezone. Additional timezone conversion here
              // causes values to "snap back" while editing.
              final startDisplay = state.startLocal;
              final endDisplay = state.endLocal;

              DateTime toLocalFromDisplay(DateTime display) => display;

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
                              SidePanelTitleHeader(
                                isOwner: widget.isOwner,
                                titleController: _titleController,
                                onTitleChanged: (v) =>
                                    bloc.add(EventDetailTitleChanged(v)),
                                onClose: () => _onCloseTapped(context),
                                hintText: context.l10n.eventTitle,
                              ),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.only(bottom: 130),
                                  child: EventDetailContent(
                                    event: state.originalEvent,
                                    localeTag: widget.localeTag,
                                    userDateFormatPattern:
                                        userDateFormatPattern,
                                    userTimeFormat: userTimeFormat,
                                    weekStartsOn: weekStartsOn,
                                    isOwner: widget.isOwner,
                                    descriptionController:
                                        _descriptionController,
                                    onDescriptionChanged: (v) => bloc.add(
                                      EventDetailDescriptionChanged(v),
                                    ),
                                    isAllDay: state.isAllDay,
                                    startLocal: startDisplay,
                                    endLocal: endDisplay,
                                    startPickerMonth: state.startPickerMonth,
                                    endPickerMonth: state.endPickerMonth,
                                    onStartPickerMonthChanged: (m) => bloc.add(
                                      EventDetailStartPickerMonthChanged(m),
                                    ),
                                    onEndPickerMonthChanged: (m) => bloc.add(
                                      EventDetailEndPickerMonthChanged(m),
                                    ),
                                    onStartChanged: (v) => bloc.add(
                                      EventDetailStartChanged(
                                        toLocalFromDisplay(v),
                                      ),
                                    ),
                                    onEndChanged: (v) => bloc.add(
                                      EventDetailEndChanged(
                                        toLocalFromDisplay(v),
                                      ),
                                    ),
                                    onAllDayChanged: (v) => bloc.add(
                                      EventDetailAllDayToggled(value: v),
                                    ),
                                    isRepeating: state.isRepeating,
                                    onRepeatingChanged: (v) => bloc.add(
                                      EventDetailRepeatingToggled(value: v),
                                    ),
                                    repeatFrequency: state.repeatFrequency,
                                    onRepeatFrequencyChanged: (v) => bloc.add(
                                      EventDetailRepeatFrequencyChanged(v),
                                    ),
                                    repeatWeekdays: state.repeatWeekdays,
                                    onRepeatWeekdaysChanged: (v) => bloc.add(
                                      EventDetailRepeatWeekdaysChanged(v),
                                    ),
                                    hasEndDate: state.hasEndDate,
                                    onHasEndDateChanged: (v) => bloc.add(
                                      EventDetailHasEndDateChanged(value: v),
                                    ),
                                    endDate: state.endDate,
                                    onEndDateChanged: (v) =>
                                        bloc.add(EventDetailEndDateChanged(v)),
                                    selectedColor: state.selectedColor,
                                    selectedCalendarId:
                                        state.selectedCalendarId,
                                    onColorChanged: (_) {},
                                    onColorOptionChanged: (opt) => bloc.add(
                                      EventDetailColorChanged(
                                        opt.color,
                                        calendarId: opt.id,
                                      ),
                                    ),
                                    selectedLocations: state.selectedLocations,
                                    onLocationsChanged: (v) => bloc.add(
                                      EventDetailLocationsChanged(v),
                                    ),
                                    selectedInvitees: state.selectedInvitees,
                                    onInviteesChanged: (v) =>
                                        bloc.add(EventDetailInviteesChanged(v)),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Positioned(
                            left: 16,
                            right: 16,
                            bottom: 16,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SizedBox(
                                  height: 42,
                                  width: double.infinity,
                                  child: GestureDetector(
                                    onTap: state.hasChanges && !state.isSaving
                                        ? () => _onSaveChanges(context)
                                        : null,
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color:
                                            state.hasChanges && !state.isSaving
                                                ? null
                                                : mainLight,
                                        gradient: state.hasChanges &&
                                                !state.isSaving
                                            ? const LinearGradient(
                                                colors: [mainText, mainText2],
                                                begin: Alignment.topLeft,
                                                end: Alignment.bottomRight,
                                              )
                                            : null,
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      alignment: Alignment.center,
                                      child: state.isSaving
                                          ? const SizedBox(
                                              width: 22,
                                              height: 22,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                                color: mainWhite,
                                              ),
                                            )
                                          : Text(
                                              context.l10n.eventSaveChanges,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .labelLarge
                                                  ?.copyWith(
                                                    color: state.hasChanges
                                                        ? mainWhite
                                                        : mainText2,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                            ),
                                    ),
                                  ),
                                ),
                                12.spaceH,
                                Row(
                                  children: [
                                    Expanded(
                                      child: SidePanelBottomIconButton(
                                        icon: SvgPicture.asset(
                                          'assets/a5_calendar_view_101.svg',
                                          width: 18,
                                          height: 18,
                                          colorFilter: const ColorFilter.mode(
                                            mainText2,
                                            BlendMode.srcIn,
                                          ),
                                        ),
                                        onTap: () {
                                          // TODO: duplicate event action
                                        },
                                      ),
                                    ),
                                    12.spaceW,
                                    Expanded(
                                      child: SidePanelBottomIconButton(
                                        icon: SvgPicture.asset(
                                          'assets/a5_calendar_view_95.svg',
                                          width: 18,
                                          height: 18,
                                          colorFilter: const ColorFilter.mode(
                                            red,
                                            BlendMode.srcIn,
                                          ),
                                        ),
                                        onTap: () => _onDeleteTap(context),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            }, // BlocBuilder<TimeZoneCubit>
          );
        },
      ),
    );
  }
}
