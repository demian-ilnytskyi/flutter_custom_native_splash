import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'dep_284.dart';
import 'dep_327.dart';

class ContactUsBlocProvider extends StatelessWidget {
  const ContactUsBlocProvider({required this.child, super.key});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => GetIt.I.get<ContactUsBloc>(),
      child: child,
    );
  }
}
