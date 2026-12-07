import 'package:flutter/material.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class EndListWidget extends StatelessWidget {
  const EndListWidget({
    this.title,
    this.description,
    this.buttonText,
    this.buttonAction,
    super.key,
    this.isEmpty = false,
  });
  final bool isEmpty;
  final String? buttonText;
  final VoidCallback? buttonAction;
  final String? title;
  final String? description;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(height: 73.h),
            AppText(
              title ?? context.l10n.noItemsAvailable,
              style: TextStyles.font20w600.copyWith(
                color: appColorBlack,
                height: 1,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 4.h),
            Text(
              description ??
                  (isEmpty
                      ? context.l10n.endListDescriptionEmpty
                      : context.l10n.endListDescription),
              style: TextStyles.font16w400.copyWith(color: backgroundlight),
              textAlign: TextAlign.center,
            ),
            if (buttonAction != null && buttonText != null) ...[
              SizedBox(height: 16.h),
              AppButton(
                text: buttonText!,
                expand: false,
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
                onPressed: buttonAction,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
