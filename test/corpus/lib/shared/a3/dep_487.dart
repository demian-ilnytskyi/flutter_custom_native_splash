import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'dep_488.dart';
import 'package:get_it/get_it.dart';

class NotificationSettingsBlocProvider extends StatelessWidget {
  const NotificationSettingsBlocProvider({
    required this.child,
    super.key,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => GetIt.I.get<NotificationSettingsBloc>(),
      child: child,
    );
  }
}
