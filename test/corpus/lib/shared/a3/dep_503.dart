import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'dep_504.dart';
import 'dep_505.dart';
import 'package:get_it/get_it.dart';

class ResetPasswordBlocProvider extends StatelessWidget {
  const ResetPasswordBlocProvider({
    required this.child,
    required this.code,
    super.key,
  });
  final Widget child;
  final String? code;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => GetIt.I.get<PasswordResetBloc>()),
        BlocProvider(
          create: (context) =>
              GetIt.I.get<CheckVerificationCodeCubit>(param1: code),
          lazy: false,
        ),
      ],
      child: child,
    );
  }
}
