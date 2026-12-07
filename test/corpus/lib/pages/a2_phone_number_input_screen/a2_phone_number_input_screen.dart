import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../shared/a2/dep_422.dart';
import '../../shared/a2/dep_426.dart';
import '../../shared/a2/dep_282.dart';
import '../../shared/a2/dep_312.dart';
import '../../shared/a2/dep_313.dart';

class PhoneNumberInputScreen extends StatelessWidget {
  const PhoneNumberInputScreen({required this.isSignUp, super.key});
  final bool isSignUp;

  @override
  Widget build(BuildContext context) {
    return PhoneNumberBlocProvider(
      child: Builder(
        builder: (context) {
          final isCodeStep = context.select(
            (PhoneNumberBloc bloc) => bloc.state.formState.isCodeStep,
          );
          return AppScaffold(
            appBar: CustomAppBar(
              path: isCodeStep
                  ? null
                  : (isSignUp ? AppRoutes.signUp : AppRoutes.login),
              onBack: isCodeStep
                  ? () => context.read<PhoneNumberBloc>().add(
                        const PhoneNumberEvent.backToPhoneInput(),
                      )
                  : null,
            ),
            bottomSafeArea: false,
            body: PhoneNumberInputBody(isSignUp: isSignUp),
          );
        },
      ),
    );
  }
}
