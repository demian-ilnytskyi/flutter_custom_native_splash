import 'package:flutter/material.dart';
import '../../shared/a3/dep_512.dart';
import '../../shared/a3/dep_514.dart';
import '../../shared/a3/dep_434.dart';

class SignUpScreen extends StatelessWidget {
  const SignUpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppScaffold(
      showSearch: false,
      resizeToAvoidBottomInset: true,
      bottomSafeArea: false,
      body: SignUpBlocProvider(child: SignUpBody()),
      bottomNavigationBar: BottomNavigationWidget(
        screenRoute: KRoute.signUp,
      ),
    );
  }
}
