import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'dep_391.dart';
import 'dep_392.dart';
import 'dep_393.dart';

class HomeBlocProvider extends StatelessWidget {
  const HomeBlocProvider({required this.child, super.key});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => GetIt.I.get<HomeWatcherBloc>(),
          lazy: false,
        ),
        BlocProvider(
          create: (context) => GetIt.I.get<AttendanceVerificationCubit>(),
        ),
        BlocProvider(create: (context) => GetIt.I.get<UrlCubit>()),
      ],
      child: child,
    );
  }
}
