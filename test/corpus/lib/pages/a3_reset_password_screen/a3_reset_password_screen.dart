import 'package:flutter/material.dart';
import '../../shared/a3/dep_503.dart';
import '../../shared/a3/dep_506.dart';
import '../../shared/a3/dep_434.dart';

class ResetPasswordScreen extends StatelessWidget {
  const ResetPasswordScreen({required this.code, super.key});
  final String? code;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      showSearch: false,
      resizeToAvoidBottomInset: true,
      bottomSafeArea: false,
      body: ResetPasswordBlocProvider(
        code: code,
        child: ResetPasswordBody(
          code: code,
        ),
      ),
      appBar: const CustomAppBar(
        path: KRoute.signIn,
      ),
    );
  }
}
