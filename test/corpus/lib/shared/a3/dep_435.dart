import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'dep_436.dart';
import 'dep_437.dart';
import 'dep_438.dart';

class CalendarBlocProvider extends StatelessWidget {
  const CalendarBlocProvider({required this.child, super.key});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) =>
              getIt<CalendarBloc>()..add(const CalendarEvent.started()),
        ),
        BlocProvider(
          create: (_) => getIt<CalendarPickerCubit>(),
        ),
      ],
      child: child,
    );
  }
}
