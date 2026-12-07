import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'dep_492.dart';
import 'package:get_it/get_it.dart';

class OnboardingBlocProvider extends StatelessWidget {
  const OnboardingBlocProvider({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => GetIt.I.get<OnboardingCubit>(),
      child: child,
    );
  }
}
