import 'dep_527.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

class CreateDeckSubmissionBlocProvider extends StatelessWidget {
  const CreateDeckSubmissionBlocProvider({required this.child, super.key});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => GetIt.I.get<CreateDeckSubmissionBloc>(),
      child: child,
    );
  }
}
