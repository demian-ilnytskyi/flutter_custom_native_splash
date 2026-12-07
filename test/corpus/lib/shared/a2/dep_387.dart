import 'package:flutter/material.dart';
import 'dep_280.dart';
import 'dep_386.dart';
import 'dep_329.dart';
import 'dep_330.dart';
import 'dep_331.dart';
import 'dep_325.dart';

class FormExampleBody extends StatelessWidget {
  const FormExampleBody({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      physics: const ScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          sliver: BlocBuilder<FormExampleBloc, FormExampleState>(
            buildWhen: (previous, current) =>
                previous.formState != current.formState,
            builder: (context, state) {
              return SliverMainAxisGroup(
                slivers: [
                  SliverList.list(
                    children: [
                      SizedBox(height: 64.h),
                      AppText(
                        'Hotel oscar victor ',
                        style: TextStyles.font20w600,
                        textColor: newablackshade,
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 32.h),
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
                        SizedBox(height: 8.h),
                        SendingTextWidget(
                          failure: state.failure,
                          sendingText: context.l10n.loggingInWait,
                          successText: null,
                          showSendingText: state.formState.processing,
                        ),
                        SizedBox(height: 8.h),
                        AppButton(
                          onPressed: () => context.read<FormExampleBloc>().add(
                                const FormExampleEvent.submitted(),
                              ),
                          text: context.l10n.submit,
                          isLoading: state.formState.processing,
                        ),
                        SafeArea(child: SizedBox(height: 16.h)),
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
