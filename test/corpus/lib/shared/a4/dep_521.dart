import 'dep_522.dart';
import 'dep_523.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

class AccountSetUpBlocProvider extends StatelessWidget {
  const AccountSetUpBlocProvider({required this.child, super.key});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => GetIt.I.get<AccountSetUpBloc>(),
        ),
        BlocProvider(
          create: (context) => GetIt.I.get<SubscribeCubit>(),
        ),
      ],
      child: child,
    );
  }
}
