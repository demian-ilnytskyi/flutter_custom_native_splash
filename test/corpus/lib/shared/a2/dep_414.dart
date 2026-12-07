import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'dep_280.dart';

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
        BlocProvider(create: (context) => GetIt.I.get<UrlCubit>()),
      ],
      child: child,
    );
  }
}
