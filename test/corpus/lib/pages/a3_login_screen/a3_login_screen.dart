import 'package:flutter/material.dart';
import '../../shared/a3/dep_480.dart';
import '../../shared/a3/dep_483.dart';
import '../../shared/a3/dep_434.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppScaffold(
      showSearch: false,
      resizeToAvoidBottomInset: true,
      bottomSafeArea: false,
      body: LoginBlocProvider(child: LoginBody()),
      bottomNavigationBar: BottomNavigationWidget(
        screenRoute: KRoute.signIn,
      ),
    );
  }
}
