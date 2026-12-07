import 'dep_636.dart';
import 'dep_525.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class FormExampleBody extends StatelessWidget {
  const FormExampleBody({super.key});

  @override
  Widget build(BuildContext context) {
    final th = Theme.of(context).textTheme;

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
                      Text(
                        'Tango ambe',
                        style: th.titleSmall?.copyWith(fontSize: 20.sp),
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
