import '../../shared/a4/dep_631.dart';
import '../../shared/a4/dep_633.dart';
import '../../shared/a4/dep_525.dart';
import 'package:flutter/material.dart';

class ForgotPasswordScreen extends StatelessWidget {
  const ForgotPasswordScreen({required this.email, super.key});
  final String? email;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      resizeToAvoidBottomInset: true,
      body: ForgotPasswordBlocProvider(
        email: email,
        child: ForgotPasswordBody(
          email: email,
        ),
      ),
      appBar: CustomAppBar(
        pathName: KRoute.signIn.name,
        title: context.l10n.forgotPassword,
      ),
    );
  }
}
