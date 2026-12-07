import 'package:flutter/material.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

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
    this.errorPadding,
  });
  final String? failureText;
  final SomeFailure? failure;
  final String? sendingText;
  final bool showSendingText;
  final String? successText;
  final bool showSuccessText;
  final TextAlign? successTextAlign;
  final EdgeInsets? padding;
  final EdgeInsets? errorPadding;

  @override
  Widget build(BuildContext context) {
    if ((failure != null && failure!.showError) || failureText != null) {
      return Padding(
        padding: errorPadding ?? EdgeInsets.zero,
        child: FailureTextWidget(failure: failure, failureText: failureText),
      );
    }
    const String? sendingTextValue =
        null; //showSendingText ? sendingText : null;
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
          style: TextStyles.font14w400.copyWith(color: textdarkgrey),
        ),
      );
    }
  }

  Widget _paddingWidget({required Widget child}) => Padding(
        padding: padding ?? EdgeInsets.only(right: 16.w, left: 16.w, top: 16.h),
        child: child,
      );
}

class FailureTextWidget extends StatelessWidget {
  const FailureTextWidget({
    super.key,
    this.failureText,
    this.failure,
    this.textAlign,
    this.textStyle,
    this.maxLines = 3,
  });
  final String? failureText;
  final SomeFailure? failure;
  final TextAlign? textAlign;
  final TextStyle? textStyle;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final failureTextValue =
        failureText ?? failure!.notServerErrorValue(context);
    Widget textWidget(String text) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgImageWidget(
              'assets/a2_chats_view_81.svg',
              size: 24.sp,
              color: null,
              fit: BoxFit.cover,
            ),
            Flexible(
              child: Text(
                text,
                textAlign: textAlign ?? TextAlign.start,
                style: textStyle ??
                    TextStyles.font12w400.copyWith(
                      color: Colors.red,
                      letterSpacing: -0.1.w,
                      fontSize: 12,
                    ),
                maxLines: maxLines,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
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
