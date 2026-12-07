import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'dep_280.dart';
import 'dep_418.dart';

class LoginEmailBlocProvider extends StatelessWidget {
  const LoginEmailBlocProvider({required this.child, super.key});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => GetIt.I.get<SignInBloc>(),
      child: child,
    );
  }
}
