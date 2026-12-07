import '../../shared/a4/dep_521.dart';
import '../../shared/a4/dep_524.dart';
import '../../shared/a4/dep_525.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AccountSetUpScreen extends StatelessWidget {
  const AccountSetUpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      resizeToAvoidBottomInset: true,
      body: const AccountSetUpBlocProvider(child: AccountSetUpBody()),
      appBar: CustomAppBar(
        pathName: null,
        onBack: () => context.read<AuthenticationBloc>().add(
              AuthenticationLogoutRequested(),
            ),
      ),
    );
  }
}
