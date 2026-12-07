import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'dep_481.dart';
import 'dep_482.dart';
import 'package:get_it/get_it.dart';

class LoginBlocProvider extends StatelessWidget {
  const LoginBlocProvider({required this.child, super.key});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => GetIt.I.get<AuthenticationServicesCubit>(),
        ),
        BlocProvider(
          create: (context) => GetIt.I.get<SignInBloc>(),
        ),
      ],
      child: child,
    );
  }
}
