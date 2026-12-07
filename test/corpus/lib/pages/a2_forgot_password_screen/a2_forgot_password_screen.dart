import 'package:flutter/material.dart';
import '../../shared/a2/dep_281.dart';
import '../../shared/a2/dep_382.dart';
import '../../shared/a2/dep_384.dart';
import '../../shared/a2/dep_282.dart';
import '../../shared/a2/dep_312.dart';
import '../../shared/a2/dep_313.dart';

class ForgotPasswordScreen extends StatelessWidget {
  const ForgotPasswordScreen({required this.email, super.key});
  final String? email;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      body: ForgotPasswordBlocProvider(
        email: email,
        child: ForgotPasswordBody(email: email),
      ),
      appBar: CustomAppBar(
        path: AppRoutes.loginEmail,
        title: context.l10n.forgotPassword,
      ),
    );
  }
}
