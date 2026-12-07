import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class SendingTextWidget extends StatelessWidget {
  const SendingTextWidget({
    this.failureText,
    this.sendingText,
    this.successText,
    this.showSendingText = false,
    this.showSuccessText = false,
    this.textAlign = TextAlign.center,
    this.padding,
    super.key,
  });

  final String? failureText;
  final String? sendingText;
  final bool showSendingText;
  final String? successText;
  final bool showSuccessText;
  final TextAlign textAlign;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    if (failureText != null && failureText!.isNotEmpty) {
      return _paddingWidget(
        child: Text(
          failureText!,
          textAlign: textAlign,
          style: AppTextStyles.bodySMedium.copyWith(
            color: AppColors.error,
          ),
        ),
      );
    }

    final sendingTextValue = showSendingText ? sendingText : null;
    final successTextValue = showSuccessText ? successText : null;

    if (sendingTextValue == null && successTextValue == null) {
      return const SizedBox.shrink();
    }

    final isSuccess = successTextValue != null;
    return _paddingWidget(
      child: Text(
        (sendingTextValue ?? successTextValue)!,
        textAlign: textAlign,
        style: AppTextStyles.bodySMedium.copyWith(
          color: isSuccess ? AppColors.success : AppColors.textSecondary,
        ),
      ),
    );
  }

  Widget _paddingWidget({required Widget child}) => Padding(
        padding:
            padding ?? EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
        child: child,
      );
}
