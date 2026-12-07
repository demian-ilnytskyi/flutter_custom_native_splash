import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'dep_638.dart';
import 'dep_734.dart';
import 'dep_736.dart';

class ChangeEmailPanel extends StatelessWidget {
  const ChangeEmailPanel({super.key, this.expand = false});

  final bool expand;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<AppLayoutBloc, AppLayoutState, AppVersionEnum>(
      selector: (state) => state.appVersionEnum,
      builder: (context, appVersion) {
        final hPadding = appVersion.isDesk
            ? 96.0
            : (appVersion.isTablet ? 48.0 : 24.0);
        final vPadding = appVersion.isDesk
            ? 64.0
            : (appVersion.isTablet ? 32.0 : 16.0);

        return Padding(
          padding: EdgeInsets.symmetric(
            horizontal: hPadding,
            vertical: vPadding,
          ),
          child:
              BlocConsumer<
                ChangeEmailVerificationCubit,
                ChangeEmailVerificationState
              >(
                listener: (context, state) {
                  if (state.success) {
                    context.dialog.showInfoActionDialog(
                      title: context.l10n.verifyEmailTitle,
                      text: context.l10n.emailUpdatedSuccess,
                      buttonText: context.l10n.loginButton,
                      onCancel: () {
                        context.goNamed(AppRoutes.welcome.name);
                      },
                    );
                  }
                },
                builder: (context, state) {
                  final failure = state.failure;
                  final isFailure = failure != null;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: expand
                        ? MainAxisAlignment.center
                        : MainAxisAlignment.start,
                    mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
                    children: [
                      Text(
                        context.l10n.verifyEmailTitle,
                        style: Theme.of(context).textTheme.headlineLarge,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        isFailure
                            ? context
                                  .l10n
                                  .changeEmailVerificationFailedDescription
                            : (state.success
                                  ? context.l10n.emailUpdatedSuccess
                                  : context
                                        .l10n
                                        .changeEmailVerificationProcessingDescription),
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      if (isFailure) ...[
                        const SizedBox(height: 32),
                        GradientButton(
                          label: context.l10n.loginButton,
                          onPressed: () =>
                              context.goNamed(AppRoutes.welcome.name),
                        ),
                      ],
                      if (!state.success && !isFailure) ...[
                        const SizedBox(height: 32),
                        const Center(child: CircularProgressIndicator()),
                      ],
                    ],
                  );
                },
              ),
        );
      },
    );
  }
}
