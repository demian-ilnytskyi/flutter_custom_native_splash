import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'dep_355.dart';
import 'dep_280.dart';
import 'dep_350.dart';

class EditProfileBlocProvider extends StatelessWidget {
  const EditProfileBlocProvider({required this.child, super.key});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => GetIt.I.get<EditProfileBloc>(),
          lazy: false,
        ),
        BlocProvider(
          create: (context) => GetIt.I.get<LocationAutocompleteBloc>(),
        ),
        BlocProvider(create: (context) => GetIt.I.get<UserPlaceCubit>()),
      ],
      child: child,
    );
  }
}
