import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'dep_474.dart';
import 'package:get_it/get_it.dart';

class FormExampleBlocProvider extends StatelessWidget {
  const FormExampleBlocProvider({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => GetIt.I.get<FormExampleBloc>(),
      child: child,
    );
  }
}
