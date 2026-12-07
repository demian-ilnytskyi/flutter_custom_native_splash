import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'dep_470.dart';
import 'package:get_it/get_it.dart';

class ForgotPasswordBlocProvider extends StatelessWidget {
  const ForgotPasswordBlocProvider({
    required this.child,
    required this.email,
    super.key,
  });
  final Widget child;
  final String? email;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => GetIt.I.get<ForgetPasswordBloc>()
        ..add(
          ForgetPasswordEvent.started(
            email,
          ),
        ),
      child: child,
    );
  }
}
