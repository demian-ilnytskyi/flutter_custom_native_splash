import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'dep_499.dart';
import 'package:get_it/get_it.dart';

class ProfileBlocProvider extends StatelessWidget {
  const ProfileBlocProvider({required this.child, super.key});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => GetIt.I.get<ProfileUsageCubit>(),
      lazy: false,
      child: child,
    );
  }
}
