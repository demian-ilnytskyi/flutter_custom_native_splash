import 'package:flutter/material.dart';
import '../../shared/a3/dep_469.dart';
import '../../shared/a3/dep_471.dart';
import '../../shared/a3/dep_434.dart';

class ForgotPasswordScreen extends StatelessWidget {
  const ForgotPasswordScreen({required this.email, super.key});
  final String? email;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      showSearch: false,
      resizeToAvoidBottomInset: true,
      bottomSafeArea: false,
      body: ForgotPasswordBlocProvider(
        email: email,
        child: ForgotPasswordBody(
          email: email,
        ),
      ),
      appBar: const CustomAppBar(
        path: KRoute.signIn,
      ),
    );
  }
}
