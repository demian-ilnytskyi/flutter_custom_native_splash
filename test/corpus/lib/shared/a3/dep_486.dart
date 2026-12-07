import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'dep_485.dart';
import 'dep_434.dart';
import 'package:go_router/go_router.dart';

class ManualCardInputBody extends StatelessWidget {
  const ManualCardInputBody({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ManualCardInputBloc, ManualCardInputState>(
      listener: (context, state) async {
        if (state.formState.isSuccess) {
          context.goNamed(KRoute.upload.name);
        }
        if (state.failure == SomeFailure.actionLimitReached) {
          unawaited(context.dialog.actionLimitDialog());
        }
      },
      builder: (context, state) {
        return Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Column(
                  children: <Widget>[
                    SizedBox(height: 24.h),
                    Text(
                      context.l10n.copyPasteText,
                      textAlign: TextAlign.center,
                      style: AppTextStyle.text14.copyWith(
                        color: context.customTheme.textText2Inverse,
                      ),
                    ),
                    SizedBox(height: 32.h),
                    TextFieldWidget(
                      hintText: context.l10n.enterYourText,
                      minLines: 6,
                      maxLines: 30,
                      hideHint: true,
                      useUnderline: false,
                      borderColor: context.customTheme.vividBlack,
                      focusBorderColor: context.customTheme.vividBlack,
                      borderWidth: 1.w,
                      keyboardType: TextInputType.multiline,
                      textCapitalization: TextCapitalization.sentences,
                      onChanged: (value) =>
                          context.read<ManualCardInputBloc>().add(
                                ManualCardInputEvent.manualTextUpdated(value),
                              ),
                      showErrorText: state.formState.isInvalid,
                      error: (context) => state.manualText.error.value(context),
                      readOnly: state.formState.processing,
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: Column(
                children: [
                  SendingTextWidget(
                    failure: state.failure,
                    sendingText: context.l10n.changesSendInProgress,
                    showSendingText: state.formState.processing,
                    successText: context.l10n.uploadSuccess,
                    showSuccessText: state.formState.isSuccess,
                  ),
                  SizedBox(height: 8.h),
                  AppButton(
                    text: context.l10n.createCard,
                    background: context.customTheme.vividBlack,
                    onPressed: () => context.read<ManualCardInputBloc>().add(
                          const ManualCardInputEvent.submitted(),
                        ),
                    isLoading: state.formState.processing,
                  ),
                  SizedBox(height: 24.h),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
