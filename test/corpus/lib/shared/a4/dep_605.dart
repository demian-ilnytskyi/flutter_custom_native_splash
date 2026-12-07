import 'empty_stub.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class NextPrimaryButton extends StatelessWidget {
  const NextPrimaryButton({
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.isEnabled = true,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isEnabled;

  @override
  Widget build(BuildContext context) {
    final theme = context.customTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final enabledBackground = AppColors.lightTheme.primary500;
    final disabledBackground = isDark
        ? theme.blackPrimary.withValues(alpha: 0.65)
        : AppColors.lightTheme.primaryDisabled;
    final foreground = AppColors.lightTheme.accentWhite;
    final disabledForeground = isDark
        ? theme.textText3Inverse
        : AppColors.lightTheme.accentWhite.withValues(alpha: 0.8);

    return SizedBox(
      width: 343.w,
      height: 48.h,
      child: ElevatedButton(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) {
              return disabledBackground;
            }
            return enabledBackground;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) {
              return disabledForeground;
            }
            return foreground;
          }),
          elevation: const WidgetStatePropertyAll(0),
          shadowColor: const WidgetStatePropertyAll(Colors.transparent),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24.r),
            ),
          ),
          textStyle: WidgetStatePropertyAll(
            AppTextStyle.bodySemi14.copyWith(
              color: foreground,
              height: 1,
            ),
          ),
        ),
        onPressed: isEnabled && !isLoading ? onPressed : null,
        child: isLoading
            ? SizedBox(
                height: 20.h,
                width: 20.h,
                child: const CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : Text(label),
      ),
    );
  }
}
