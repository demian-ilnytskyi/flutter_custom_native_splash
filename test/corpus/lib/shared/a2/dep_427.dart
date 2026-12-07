import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'empty_stub.dart';

class PhoneNumberBlocProvider extends StatelessWidget {
  const PhoneNumberBlocProvider({required this.child, super.key});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => GetIt.I.get<PhoneNumberBloc>(),
      child: child,
    );
  }
}
