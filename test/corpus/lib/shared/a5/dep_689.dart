import 'package:flutter/material.dart';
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
        child: FailureTextWidget(failure: failure, failureText: failureText),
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
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: textdarkgrey),
        ),
      );
    }
  }

  Widget _paddingWidget({required Widget child}) => Padding(
        padding: padding ?? const EdgeInsets.only(right: 16, left: 16, top: 16),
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
  });
  final String? failureText;
  final SomeFailure? failure;
  final TextAlign? textAlign;
  final TextStyle? textStyle;

  @override
  Widget build(BuildContext context) {
    final failureTextValue =
        failureText ?? failure!.notServerErrorValue(context);
    Widget textWidget(String text) => Text(
          text,
          textAlign: textAlign ?? TextAlign.start,
          style: textStyle ??
              Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: Colors.red),
          maxLines: 3,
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
