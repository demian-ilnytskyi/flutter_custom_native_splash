import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'dep_800.dart';
import 'dep_801.dart';

class InAppNotificationBlocProvider extends StatelessWidget {
  const InAppNotificationBlocProvider({required this.child, super.key});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => GetIt.I.get<UrlCubit>()),
        BlocProvider(
          create: (context) => GetIt.I.get<RemindNotificationCubit>(),
        ),
      ],
      child: child,
    );
  }
}
