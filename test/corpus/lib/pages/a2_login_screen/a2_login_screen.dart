import 'package:flutter/material.dart';
import '../../shared/a2/dep_414.dart';
import '../../shared/a2/dep_415.dart';
import '../../shared/a2/dep_282.dart';
import '../../shared/a2/dep_312.dart';
import '../../shared/a2/dep_313.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppScaffold(
      appBar: CustomAppBar(path: AppRoutes.welcome),
      bottomSafeArea: false,
      body: LoginBlocProvider(child: LoginBody()),
    );
  }
}
