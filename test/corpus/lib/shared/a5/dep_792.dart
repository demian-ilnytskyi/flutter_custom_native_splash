import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'dep_638.dart';
import 'dep_791.dart';
import 'dep_684.dart';
import 'dep_793.dart';
import 'dep_688.dart';
import 'dep_794.dart';

class ForgotPasswordBody extends StatelessWidget {
  const ForgotPasswordBody({super.key, this.email});
  final String? email;

  @override
  Widget build(BuildContext context) {
    final theme = context.appThemeExt;

    return BlocSelector<AppLayoutBloc, AppLayoutState, AppVersionEnum>(
      selector: (state) => state.appVersionEnum,
      builder: (context, appVersion) {
        final hPadding =
            appVersion.isDesk ? 96.0 : (appVersion.isTablet ? 48.0 : 24.0);
        final vPadding =
            appVersion.isDesk ? 64.0 : (appVersion.isTablet ? 32.0 : 16.0);

        return SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: hPadding,
              vertical: vPadding,
            ),
            child: BlocConsumer<ForgetPasswordBloc, ForgetPasswordState>(
              listener: (context, state) {
                if (state.formState == ForgetPasswordEnum.success) {
                  // Navigate to verify email reset screen for password reset
                  context.goNamed(
                    AppRoutes.verifyEmailReset.name,
                    queryParameters: {UrlParameters.email: state.email.value},
                  );
                }
              },
              builder: (context, state) {
                final isLoading = state.formState.isSending;
                final showErrors = state.formState.isInvalid;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      context.l10n.forgotPasswordScreenTitle,
                      style: Theme.of(context).textTheme.headlineLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      context.l10n.forgotPasswordScreenSubtitle,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 32),
                    TextFieldWidget(
                      hintText: context.l10n.emailHintText,
                      keyboardType: TextInputType.emailAddress,
                      autofillHints: const [AutofillHints.email],
                      onChanged: (v) => context.read<ForgetPasswordBloc>().add(
                            ForgetPasswordEvent.emailUpdated(v),
                          ),
                      readOnly: isLoading,
                      error: (ctx) => state.email.error.value(ctx),
                      showErrorText: showErrors,
                      radius: 12,
                      borderColor: inputBorderDark,
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 12,
                      ),
                      hideHint: true,
                      hintColor: theme.textSecondary,
                      textColor: theme.textPrimary,
                      hideErrorBorder: true,
                    ),
                    const SizedBox(height: 32),
                    GradientButton(
                      label: context.l10n.sendResetLinkButton,
                      isLoading: isLoading,
                      onPressed: isLoading
                          ? null
                          : () => context.read<ForgetPasswordBloc>().add(
                                const ForgetPasswordEvent.sendResetCode(),
                              ),
                    ),
                    const SizedBox(height: 12),
                    AppButton(
                      text: context.l10n.backToLoginButton,
                      background: Colors.transparent,
                      borderRadius: 16,
                      textColor: theme.textPrimary,
                      padding: const EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 16,
                      ),
                      textStyle: Theme.of(context)
                          .textTheme
                          .labelLarge
                          ?.copyWith(fontSize: 16, fontWeight: FontWeight.w400),
                      onPressed: () => context.goNamed(AppRoutes.welcome.name),
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }
}
