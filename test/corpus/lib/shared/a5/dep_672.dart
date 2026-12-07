import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'dep_638.dart';
import 'dep_653.dart';
import 'dep_665.dart';
import 'dep_673.dart';
import 'dep_674.dart';
import 'dep_675.dart';
import 'dep_676.dart';
import 'dep_677.dart';

class CalendarBlocProvider extends StatelessWidget {
  const CalendarBlocProvider({
    required this.child,
    this.initSelectEventId,
    this.initSelectEventDate,
    this.initViewMode,
    super.key,
  });

  final Widget child;
  final String? initSelectEventId;
  final DateTime? initSelectEventDate;
  final CalendarViewMode? initViewMode;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<CalendarBloc>(
          create: (_) => GetIt.I.get<CalendarBloc>(
            param1: (initSelectEventId, initSelectEventDate, initViewMode),
          ),
        ),
        BlocProvider<CalendarGroupsCubit>(
          create: (_) => GetIt.I.get<CalendarGroupsCubit>()..load(),
        ),
        BlocProvider(
          create: (_) => GetIt.I.get<SheetSelectorBloc>()
            ..add(const SheetSelectorEvent.loadDashboard(onlyPalettes: true)),
        ),
        BlocProvider(create: (_) => GetIt.I.get<DashboardModeBloc>()),
        BlocProvider(create: (_) => GetIt.I.get<CanvasBloc>()),
        BlocProvider(create: (_) => GetIt.I.get<DrawingToolsBloc>()),
      ],
      child: PaletteSheetPenOptionsShapeSyncListeners(child: child),
    );
  }
}
