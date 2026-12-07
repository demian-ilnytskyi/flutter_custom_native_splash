import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'dep_485.dart';
import 'package:get_it/get_it.dart';

class ManualCardInputBlocProvider extends StatelessWidget {
  const ManualCardInputBlocProvider({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => GetIt.I.get<ManualCardInputBloc>(),
      child: child,
    );
  }
}
