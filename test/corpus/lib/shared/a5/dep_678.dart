import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'dep_638.dart';
import 'dep_653.dart';
import 'dep_665.dart';
import 'dep_679.dart';
import 'dep_680.dart';
import 'dep_681.dart';
import 'dep_673.dart';
import 'dep_674.dart';
import 'dep_675.dart';
import 'dep_676.dart';
import 'dep_682.dart';
import 'dep_683.dart';
import 'dep_684.dart';
import 'dep_685.dart';
import 'dep_686.dart';
import 'dep_687.dart';
import 'dep_688.dart';
import 'dep_689.dart';

Future<void> showCalendarColorFilterDialog(BuildContext context) async {
  final t = context.appThemeExt;
  final calendarBloc = context.read<CalendarBloc>();
  final calendarGroupsCubit = context.read<CalendarGroupsCubit>();
  final sheetSelectorBloc = context.read<SheetSelectorBloc>();
  final dashboardModeBloc = context.read<DashboardModeBloc>();
  final drawingToolsBloc = context.read<DrawingToolsBloc>();
  final penOptionsBloc = context.read<PenOptionsBloc>();
  final shapeOptionsBloc = context.read<ShapeOptionsBloc>();
  final canvasBloc = context.read<CanvasBloc>();
  final initialHidden = Set<String>.from(calendarBloc.state.hiddenCalendarIds);

  await showDialog<void>(
    context: context,
    builder: (dialogContext) {
      return MultiBlocProvider(
        providers: [
          BlocProvider<CalendarGroupsFilterBloc>(
            create: (_) => GetIt.I.get<CalendarGroupsFilterBloc>()
              ..add(CalendarGroupsFilterEvent.init(hiddenIds: initialHidden)),
          ),
          BlocProvider<CalendarGroupsCubit>.value(value: calendarGroupsCubit),
          BlocProvider<SheetSelectorBloc>.value(value: sheetSelectorBloc),
          BlocProvider<DashboardModeBloc>.value(value: dashboardModeBloc),
          BlocProvider<DrawingToolsBloc>.value(value: drawingToolsBloc),
          BlocProvider<PenOptionsBloc>.value(value: penOptionsBloc),
          BlocProvider<ShapeOptionsBloc>.value(value: shapeOptionsBloc),
          BlocProvider<CanvasBloc>.value(value: canvasBloc),
        ],
        child: _CalendarColorFilterDialog(theme: t, calendarBloc: calendarBloc),
      );
    },
  );
}

class _CalendarColorFilterDialog extends StatelessWidget {
  const _CalendarColorFilterDialog({
    required this.theme,
    required this.calendarBloc,
  });

  final AppThemeExtension theme;
  final CalendarBloc calendarBloc;

  @override
  Widget build(BuildContext context) {
    final t = theme;
    return BlocConsumer<CalendarGroupsFilterBloc, CalendarGroupsFilterState>(
      listenWhen: (prev, curr) =>
          prev.groups != curr.groups || (!prev.savingDone && curr.savingDone),
      listener: (context, state) {
        context.read<CalendarGroupsCubit>().syncGroups(state.groups);
        if (state.savingDone) {
          calendarBloc
            ..add(
              CalendarBlocEvent.calendarColorFiltersApply(
                Set<String>.from(state.draftHiddenIds),
              ),
            )
            ..add(const CalendarBlocEvent.eventsLoadRequested());
          Navigator.of(context).pop();
        }
      },
      builder: (context, state) {
        return PopScope(
          canPop: !state.isSaving,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 800, maxHeight: 800),
              child: Material(
                color: Colors.transparent,
                child: Container(
                  decoration: BoxDecoration(
                    color: t.mainWhite,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: t.inputBorder),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.14),
                        blurRadius: 26,
                        offset: const Offset(0, 14),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        _CalendarFilterDialogHeader(
                          theme: t,
                          canClose: !state.isSaving,
                        ),
                        Expanded(
                          child: _CalendarGroupsList(state: state, theme: t),
                        ),
                        _CalendarGroupNewInput(theme: t),
                        GradientButton(
                          label: context.l10n.done,
                          isLoading: state.isSaving,
                          onPressed: state.canApplyDone && !state.isSaving
                              ? () {
                                  context.read<CalendarGroupsFilterBloc>().add(
                                        const CalendarGroupsFilterEvent
                                            .applySelection(),
                                      );
                                }
                              : null,
                          verticalPadding: 12,
                          labelStyle:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w500,
                                    fontSize: 16,
                                  ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CalendarFilterDialogHeader extends StatelessWidget {
  const _CalendarFilterDialogHeader({
    required this.theme,
    this.canClose = true,
  });

  final AppThemeExtension theme;
  final bool canClose;

  @override
  Widget build(BuildContext context) {
    final t = theme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              context.l10n.calendarFilterTitle,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: t.mainText,
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
            ),
          ),
          InkWell(
            onTap: canClose ? () => Navigator.of(context).pop() : null,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: 38,
              height: 38,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: t.mainLight,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: t.borderLight),
              ),
              child: Icon(Icons.close, size: 18, color: t.mainText2),
            ),
          ),
        ],
      ),
    );
  }
}

class _CalendarGroupsList extends StatelessWidget {
  const _CalendarGroupsList({required this.state, required this.theme});

  final CalendarGroupsFilterState state;
  final AppThemeExtension theme;

  @override
  Widget build(BuildContext context) {
    final groups = state.groups;
    return ListView.builder(
      padding: const EdgeInsets.only(top: 4, bottom: 8),
      itemCount: groups.length,
      itemBuilder: (context, index) {
        final group = groups[index];
        final isHidden = state.draftHiddenIds.contains(group.id);
        final visibleCount = groups.length - state.draftHiddenIds.length;
        final isLastVisible = !isHidden && visibleCount == 1;
        final isPending = group.id == state.actionGroupTempId &&
            state.actionStatus == LoadingStatus.loading;
        final tileError = state.tileErrors[group.id];
        final isEditing = state.editingGroupId == group.id;
        final bloc = context.read<CalendarGroupsFilterBloc>();
        return CategoryFilterTile(
          key: ValueKey(group.id),
          name: group.name,
          color: group.color,
          isChecked: !isHidden,
          isToggleDisabled: isLastVisible,
          isEditing: isEditing,
          canDelete: groups.length > 1 && !isPending,
          isPending: isPending,
          trailingError: tileError != null
              ? FailureTextWidget(failure: tileError, textAlign: TextAlign.end)
              : null,
          onToggle: () =>
              bloc.add(CalendarGroupsFilterEvent.toggleGroup(id: group.id)),
          onEditToggle: () => bloc.add(
            CalendarGroupsFilterEvent.setEditingGroup(
              isEditing ? null : group.id,
            ),
          ),
          onConfirmEdit: (String name, Color color) {
            final colorHex = colorToHex(color) ?? 'Delta kil';
            bloc.add(
              CalendarGroupsFilterEvent.updateGroup(
                id: group.id,
                name: name,
                colorHex: colorHex,
              ),
            );
          },
          onDelete: () async {
            final confirmed = await showDeleteCalendarConfirmDialog(context);
            if (confirmed) {
              bloc.add(CalendarGroupsFilterEvent.deleteGroup(id: group.id));
            }
          },
        );
      },
    );
  }
}

class _CalendarGroupNewInput extends StatefulWidget {
  const _CalendarGroupNewInput({required this.theme});

  final AppThemeExtension theme;

  @override
  State<_CalendarGroupNewInput> createState() => _CalendarGroupNewInputState();
}

class _CalendarGroupNewInputState extends State<_CalendarGroupNewInput> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  Color _selectedColor = const Color(0xFFFF8E15);

  @override
  void initState() {
    super.initState();
    _selectedColor = fallbackCalendarColorOptions(context).first.color;
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _startCreating() {
    final isPremium = context.read<SubscriptionWatcherBloc>().state.isPremium;
    final bloc = context.read<CalendarGroupsFilterBloc>();

    if (!isPremium && bloc.state.groups.length >= 3) {
      context.pushNamed(AppRoutes.paywall.name);
      return;
    }

    if (bloc.state.isCreatingGroup) {
      _focusNode.requestFocus();
      return;
    }
    _controller.clear();
    setState(
      () => _selectedColor = fallbackCalendarColorOptions(context).first.color,
    );
    bloc.add(const CalendarGroupsFilterEvent.startCreatingGroup());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNode.requestFocus();
    });
  }

  void _cancel() {
    context.read<CalendarGroupsFilterBloc>().add(
          const CalendarGroupsFilterEvent.cancelCreatingGroup(),
        );
    _controller.clear();
  }

  void _save() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    context.read<CalendarGroupsFilterBloc>().add(
          CalendarGroupsFilterEvent.saveNewGroup(
            name: text,
            colorHex: colorToHex(_selectedColor) ?? 'Delta kil',
          ),
        );
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.theme;
    return BlocBuilder<CalendarGroupsFilterBloc, CalendarGroupsFilterState>(
      buildWhen: (prev, curr) => prev.isCreatingGroup != curr.isCreatingGroup,
      builder: (context, state) {
        if (state.isCreatingGroup) {
          return Column(
            children: [
              _NewCalendarDraftRow(
                theme: t,
                controller: _controller,
                focusNode: _focusNode,
                selectedColor: _selectedColor,
                onColorChanged: (c) => setState(() => _selectedColor = c),
                onCancel: _cancel,
                onSave: _save,
              ),
              16.spaceH,
            ],
          );
        }
        return Column(
          children: [
            _CalendarFilterNewCalendarField(
              theme: t,
              onPressed: _startCreating,
            ),
            16.spaceH,
          ],
        );
      },
    );
  }
}

class _CalendarFilterNewCalendarField extends StatelessWidget {
  const _CalendarFilterNewCalendarField({
    required this.theme,
    required this.onPressed,
  });

  final AppThemeExtension theme;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final t = theme;
    return SizedBox(
      height: 51,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            color: t.mainLight,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: t.borderLight),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 8),
          alignment: Alignment.center,
          child: Row(
            children: [
              Icon(Icons.add_circle_outline, size: 18, color: t.mainText2),
              8.spaceW,
              Expanded(
                child: Text(
                  context.l10n.calendarFilterNewCalendarHint,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: t.mainText2,
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                      ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NewCalendarDraftRow extends StatelessWidget {
  const _NewCalendarDraftRow({
    required this.theme,
    required this.controller,
    required this.focusNode,
    required this.selectedColor,
    required this.onColorChanged,
    required this.onCancel,
    required this.onSave,
  });

  final AppThemeExtension theme;
  final TextEditingController controller;
  final FocusNode focusNode;
  final Color selectedColor;
  final ValueChanged<Color> onColorChanged;
  final VoidCallback onCancel;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final t = theme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Container(
        decoration: BoxDecoration(
          color: t.mainWhite,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: t.borderLight),
        ),
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CategoryColorSelectionButton(
              color: selectedColor,
              onColorSelected: onColorChanged,
            ),
            12.spaceW,
            Expanded(
              child: TextField(
                controller: controller,
                focusNode: focusNode,
                onSubmitted: (_) => onSave(),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: t.mainLight,
                  hintText: context.l10n.calendarFilterNewCalendarHint,
                  hintStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: t.mainText2,
                        fontWeight: FontWeight.w400,
                      ),
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: t.borderLight),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: t.borderLight),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: t.borderLight),
                  ),
                ),
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: t.mainText,
                      fontWeight: FontWeight.w400,
                    ),
              ),
            ),
            8.spaceW,
            InkWell(
              onTap: onCancel,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: t.mainLight,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: t.borderLight),
                ),
                alignment: Alignment.center,
                child: SvgPicture.asset(
                  'assets/a5_calendar_view_95.svg',
                  width: 18,
                  height: 18,
                  colorFilter: const ColorFilter.mode(
                    Colors.red,
                    BlendMode.srcIn,
                  ),
                ),
              ),
            ),
            8.spaceW,
            AnimatedBuilder(
              animation: controller,
              builder: (context, _) {
                final canSave = controller.text.trim().isNotEmpty;
                return InkWell(
                  onTap: canSave ? onSave : null,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: canSave ? t.mainText2 : t.mainLight,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: t.borderLight),
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      Icons.check,
                      size: 18,
                      color: canSave ? t.mainWhite : t.mainText2,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
