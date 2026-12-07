import 'empty_stub.dart';
import 'empty_stub.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SendingTextWidget extends StatelessWidget {
  const SendingTextWidget({
    required this.failure,
    required this.sendingText,
    required this.successText,
    this.showSendingText = false,
    this.showSuccessText = false,
    super.key,
    this.successTextAlign,
    this.padding,
    this.failureText,
  });
  final String? failureText;
  final SomeFailure? failure;
  final String? sendingText;
  final bool showSendingText;
  final String? successText;
  final bool showSuccessText;
  final TextAlign? successTextAlign;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    if ((failure != null && failure!.showError) || failureText != null) {
      return _paddingWidget(
        child: Row(
          spacing: 4.w,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SvgImageWidget(
              KIconPath.error,
              size: 16.sp,
              color: context.customTheme.semanticError300,
            ),
            Expanded(
              child: FailureTextWidget(
                failureText: failureText,
                failure: failure,
              ),
            ),
          ],
        ),
      );
    }
    final sendingTextValue = showSendingText ? sendingText : null;
    final successTextValue = showSuccessText ? successText : null;
    if (sendingTextValue == null && successTextValue == null) {
      return const SizedBox.shrink();
    } else {
      return _paddingWidget(
        child: Text(
          (sendingTextValue ?? successTextValue)!,
          textAlign: showSuccessText
              ? successTextAlign ?? TextAlign.start
              : TextAlign.start,
          style: AppTextStyle.bodyMedium12.copyWith(
            color: context.customTheme.textText2Inverse,
          ),
        ),
      );
    }
  }

  Widget _paddingWidget({required Widget child}) => Padding(
        padding: padding ??
            const EdgeInsets.only(
              right: KPadding.kPaddingSize16,
              left: KPadding.kPaddingSize16,
              top: KPadding.kPaddingSize16,
            ),
        child: child,
      );
}

class FailureTextWidget extends StatelessWidget {
  const FailureTextWidget({
    super.key,
    this.failureText,
    this.failure,
    this.textStyle,
    this.textAlign,
    this.maxLines,
  });
  final String? failureText;
  final SomeFailure? failure;
  final TextStyle? textStyle;
  final TextAlign? textAlign;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    final failureTextValue =
        failureText ?? failure!.notServerErrorValue(context);
    Widget textWidget(String text) => Text(
          text,
          textAlign: textAlign ?? TextAlign.start,
          style: textStyle ??
              AppTextStyle.bodyMedium12.copyWith(
                color: context.customTheme.semanticError300,
              ),
          maxLines: maxLines,
        );
    if (failureTextValue != null) {
      return textWidget(failureTextValue);
    } else {
      return BlocBuilder<FailureWatcherBloc, FailureWatcherState>(
        builder: (context, state) {
          return textWidget(state.failureText(context));
        },
      );
    }
  }
}
