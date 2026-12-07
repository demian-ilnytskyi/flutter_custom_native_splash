import 'package:flutter/material.dart';
import 'dep_638.dart';
import 'dep_796.dart';
import 'dep_793.dart';
import 'dep_798.dart';
import 'dep_689.dart';
import 'dep_794.dart';

class FormExampleBody extends StatelessWidget {
  const FormExampleBody({super.key});

  @override
  Widget build(BuildContext context) {
    final th = Theme.of(context).textTheme;

    return CustomScrollView(
      physics: const ScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: BlocBuilder<FormExampleBloc, FormExampleState>(
            buildWhen: (previous, current) =>
                previous.formState != current.formState,
            builder: (context, state) {
              return SliverMainAxisGroup(
                slivers: [
                  SliverList.list(
                    children: [
                      const SizedBox(height: 64),
                      AppText(
                        'Hotel oscar victor ',
                        style: th.titleSmall?.copyWith(fontSize: 20),
                        textColor: newablackshade,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 32),
                      TextFieldWidget(
                        onChanged: (String value) => context
                            .read<FormExampleBloc>()
                            .add(FormExampleEvent.referralCodeUpdated(value)),
                        readOnly: state.formState.processing,
                        error: (context) =>
                            state.referralCode.error?.value(context),
                        showErrorText: state.formState.isInvalid,
                        hintText: 'Alpha hotel os',
                      ),
                    ],
                  ),
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        const SizedBox(height: 8),
                        SendingTextWidget(
                          failure: state.failure,
                          sendingText: context.l10n.loggingInWait,
                          successText: null,
                          showSendingText: state.formState.processing,
                        ),
                        const SizedBox(height: 8),
                        AppButton(
                          onPressed: () => context.read<FormExampleBloc>().add(
                                const FormExampleEvent.submitted(),
                              ),
                          text: context.l10n.save,
                          isLoading: state.formState.processing,
                        ),
                        const SafeArea(child: SizedBox(height: 16)),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
