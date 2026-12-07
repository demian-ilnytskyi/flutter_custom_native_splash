import 'package:flutter/material.dart';
import '../../shared/a2/dep_417.dart';
import '../../shared/a2/dep_419.dart';
import '../../shared/a2/dep_282.dart';
import '../../shared/a2/dep_312.dart';
import '../../shared/a2/dep_313.dart';

class LoginEmailScreen extends StatelessWidget {
  const LoginEmailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppScaffold(
      appBar: CustomAppBar(path: AppRoutes.login),
      bottomSafeArea: false,
      body: LoginEmailBlocProvider(child: LoginEmailBody()),
    );
  }
}
