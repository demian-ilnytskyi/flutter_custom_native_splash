import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'dep_477.dart';
import 'dep_478.dart';
import 'package:get_it/get_it.dart';

class HomeBlocProvider extends StatelessWidget {
  const HomeBlocProvider({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        context.read<TutorialCubit>().maybeShow();
        return GetIt.I.get<HomeBloc>();
      },
      child: child,
    );
  }
}
