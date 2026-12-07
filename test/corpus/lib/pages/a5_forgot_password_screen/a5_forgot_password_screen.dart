import 'package:flutter/material.dart';
import '../../shared/a5/dep_790.dart';
import '../../shared/a5/dep_792.dart';
import '../../shared/a5/dep_684.dart';
import '../../shared/a5/dep_728.dart';

class ForgotPasswordScreen extends StatelessWidget {
  const ForgotPasswordScreen({required this.email, super.key});
  final String? email;

  @override
  Widget build(BuildContext context) {
    return ForgotPasswordBlocProvider(
      email: email,
      child: AppScaffold(
        backgroundColor: context.appThemeExt.surface,
        body: Center(
          child: SizedBox(width: 750, child: ForgotPasswordBody(email: email)),
        ),
      ),
    );
  }
}
