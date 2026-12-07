import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'dep_280.dart';
import 'dep_327.dart';
import 'dep_329.dart';
import 'dep_330.dart';
import 'dep_307.dart';
import 'dep_331.dart';
import 'dep_325.dart';

class ContactUsBody extends StatelessWidget {
  const ContactUsBody({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ContactUsBloc, ContactUsState>(
      listener: (context, state) {
        if (state.status == ContactUsStatus.success) {
          context.pop();
          context.dialog.showSuccessDialog(
            title: context.l10n.thanksForReachingOut,
            description: context.l10n.weWillGetBackToYou,
            onClose: () => context.goNamed(AppRoutes.helpCenter.name),
          );
        }
      },
      builder: (context, state) {
        return PopScope(
          canPop: state.status != ContactUsStatus.sending,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    physics: const ScrollPhysics(),
                    children: [
                      AppText(
                        context.l10n.shareYourQuestionOrFeedback,
                        style: TextStyles.font16w600,
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 16.h),
                      TextFieldWidget(
                        onChanged: (value) => context.read<ContactUsBloc>().add(
                              ContactUsEvent.messageChanged(value),
                            ),
                        hintText: context.l10n.tellUsMore,
                        minLines: 10,
                        maxLines: 25,
                        maxLength: state.reportMaxLength,
                        borderColor: newappcolor,
                        error: state.message.error.value,
                        keyboardType: TextInputType.multiline,
                        textCapitalization: TextCapitalization.sentences,
                        showErrorText: state.status == ContactUsStatus.invalid,
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 8.h),
                SendingTextWidget(
                  failure: state.failure,
                  sendingText: context.l10n.sending,
                  successText: null,
                  showSendingText: state.status == ContactUsStatus.sending,
                ),
                SizedBox(height: 8.h),
                AppButton(
                  padding: EdgeInsets.symmetric(vertical: 18.h),
                  textStyle: TextStyles.font20w600.copyWith(
                    color: appColorWhite,
                  ),
                  onPressed: () => context.read<ContactUsBloc>().add(
                        const ContactUsEvent.submit(),
                      ),
                  text: context.l10n.submit,
                  isLoading: state.status == ContactUsStatus.sending,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
