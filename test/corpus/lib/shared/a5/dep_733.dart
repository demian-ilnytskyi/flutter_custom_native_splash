import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'dep_734.dart';

class ChangeEmailVerificationBlocProvider extends StatelessWidget {
  const ChangeEmailVerificationBlocProvider({
    required this.child,
    required this.code,
    super.key,
  });

  final Widget child;
  final String code;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          GetIt.I<ChangeEmailVerificationCubit>()..verifyEmail(code),
      child: child,
    );
  }
}
