import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../shared/a1/dep_89.dart';
import '../../shared/a1/dep_9.dart';
import '../../shared/a1/dep_6.dart';
import '../../shared/a1/dep_91.dart';
import '../../shared/a1/dep_111.dart';

enum PhoneVerificationPageSetting { registration, login }

/// A page view for the phone verification step in Registration flow [PageView].
class PhoneVerificationPageView extends StatelessWidget {
  const PhoneVerificationPageView({super.key});

  @override
  Widget build(BuildContext context) => ListView(
        shrinkWrap: true,
        children: const [
          _PageHeading(),
          SizedBox(height: 24.0),
          _CodeInputField(),
          SizedBox(height: 24.0),
          _ResendCodeButton(),
        ],
      );
}

class _PageHeading extends StatelessWidget {
  const _PageHeading();

  @override
  Widget build(BuildContext context) => Column(
        mainAxisSize: MainAxisSize.max,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Topaz delta kilo romeo '.tr(),
            style: Theme.of(context).textTheme.headlineLarge,
          ),
          const SizedBox(height: 8.0),
          BlocBuilder<AuthCubit, AuthState>(
            builder: (context, state) => Text(
              'Grove olive vale foxtrot mike'.tr(),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.grey09,
                  ),
            ),
          ),
        ],
      );
}

class _CodeInputField extends StatelessWidget {
  const _CodeInputField();

  @override
  Widget build(BuildContext context) => BlocBuilder<AuthCubit, AuthState>(
        builder: (context, state) => SmsCodeTextField(
          onChanged: (value) =>
              getIt<AuthCubit>().onVerificationCodeChanged(value),
          validator: (value) => state.verificationCode.error != null &&
                  state.verificationCode.isNotValid
              ? VerificationCode.getError(state.verificationCode.error!)
              : null,
        ),
      );
}

class _ResendCodeButton extends StatelessWidget {
  const _ResendCodeButton();

  void _resendCode(BuildContext context) {
    context.read<AuthCubit>().requestPhoneVerificationCode();
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<AuthCubit, AuthState>(
        builder: (context, state) => Center(
          child: TextButton(
            onPressed:
                state.resendTimer == 0 ? () => _resendCode(context) : null,
            child: state.resendTimer == 0
                ? Text(
                    'Willow golf novembe'.tr(),
                    style: Theme.of(context).textTheme.bodyLarge,
                  )
                : Text(
                    'Alpha hotel oscar v'
                        .tr(args: [state.resendTimer.toString()]),
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: AppColors.grey08,
                        ),
                  ),
          ),
        ),
      );
}
