import 'empty_stub.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

class AgreeDialog extends StatelessWidget {
  const AgreeDialog({
    required this.confirmButtonText,
    required this.title,
    super.key,
    this.cancelButtonText,
    this.description,
    this.confirmButtonColor,
    this.confirmButtonTextColor,
    this.cancelButtonColor,
    this.cancelButtonTextColor,
    this.cancelButtonBorderColor,
  });
  final String confirmButtonText;
  final String? cancelButtonText;
  final String title;
  final String? description;
  final Color? confirmButtonColor;
  final Color? confirmButtonTextColor;
  final Color? cancelButtonColor;
  final Color? cancelButtonTextColor;
  final Color? cancelButtonBorderColor;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      width: double.infinity,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            style: AppTextStyle.headingsH2Semibold24.copyWith(
              color: context.customTheme.textText1Inverse,
            ),
          ),
          if (description != null) ...[
            SizedBox(
              height: 8.w,
            ),
            Text(
              description!,
              style: AppTextStyle.bodyMedium12.copyWith(
                color: context.customTheme.textText2Inverse,
              ),
            ),
          ],
          SizedBox(
            height: 24.w,
          ),
          if (cancelButtonText != null)
            Row(
              spacing: 8.w,
              children: [
                Expanded(
                  child: AppButton(
                    text: confirmButtonText,
                    onPressed: () => context.pop(true),
                    background: confirmButtonColor ??
                        (isDark
                            ? context.customTheme.accentWhite
                            : context.customTheme.primary500),
                    textColor: confirmButtonTextColor ??
                        (isDark
                            ? context.customTheme.blackPrimary
                            : context.customTheme.accentWhite),
                  ),
                ),
                Expanded(
                  child: AppButton(
                    text: cancelButtonText!,
                    onPressed: () => context.pop(false),
                    background: cancelButtonColor ?? Colors.transparent,
                    borderWidth: cancelButtonColor != null ? 0 : 1.w,
                    borderColor: cancelButtonBorderColor ??
                        (isDark
                            ? context.customTheme.accentWhite
                            : context.customTheme.primary500),
                    textColor: cancelButtonTextColor ??
                        (isDark
                            ? context.customTheme.accentWhite
                            : context.customTheme.primary500),
                  ),
                ),
              ],
            )
          else
            AppButton(
              text: confirmButtonText,
              onPressed: () => context.pop(true),
              expand: false,
              background: confirmButtonColor,
              textColor: confirmButtonTextColor,
              padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 56.w),
            ),
        ],
      ),
    );
  }
}
