import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class AppInputDecoration {
  InputDecoration inputDecoration(
    BuildContext context, {
    String? hintText,
    String? helperText,
    String? errorText,
    Widget? suffixIcon,
    Widget? prefixIcon,
    Color? backgroundColor,
    EdgeInsets? contentPadding,
    double? borderRadius,
    bool filled = true,
  }) =>
      InputDecoration(
        hintText: hintText,
        suffixIcon: suffixIcon,
        hintStyle: AppTextStyles.bodyM.copyWith(color: AppColors.textInactive),
        helperText: helperText,
        helperStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.grey09,
            ),
        prefixIcon: prefixIcon,
        helperMaxLines: null,
        errorText: errorText,
        errorStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.error,
            ),
        errorMaxLines: 5,
        contentPadding: contentPadding ??
            EdgeInsets.symmetric(
              horizontal: 12.w,
              vertical: 13.h,
            ),
        filled: filled,
        fillColor: backgroundColor ?? AppColors.surfaceGeneralLight25,
        border: _getInputBorder(null, borderRaidus: borderRadius),
        enabledBorder: _getInputBorder(null, borderRaidus: borderRadius),
        focusedBorder: _getInputBorder(null, borderRaidus: borderRadius),
        errorBorder:
            _getInputBorder(AppColors.error, borderRaidus: borderRadius),
        focusedErrorBorder:
            _getInputBorder(AppColors.error, borderRaidus: borderRadius),
        disabledBorder:
            _getInputBorder(Colors.transparent, borderRaidus: borderRadius),
      );

  InputDecoration searchInputDecoration(
    BuildContext context, {
    void Function()? onBackButtonPressed,
    void Function()? onClearContent,
    String? hintText,
    String? helperText,
    String? errorText,
    bool enabled = true,
    bool isContentEmpty = true,
  }) =>
      InputDecoration(
        enabled: enabled,
        filled: true,
        fillColor: AppColors.white,
        hintText: hintText,
        hintStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: AppColors.greyLastReadable,
            ),
        helperText: helperText,
        helperStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.grey09,
            ),
        helperMaxLines: null,
        errorText: errorText,
        errorStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.error,
            ),
        errorMaxLines: null,
        contentPadding: EdgeInsets.all(
          12.sp,
        ),
        suffixIcon: isContentEmpty
            ? null
            : Padding(
                padding: EdgeInsets.zero,
                child: IconButton(
                  onPressed: onClearContent,
                  icon: Icon(
                    Icons.clear_rounded,
                    color: AppColors.grey09,
                  ),
                ),
              ),
        border: _getInputBorder(AppColors.grey07),
        enabledBorder: _getInputBorder(AppColors.grey07),
        focusedBorder: _getInputBorder(AppColors.primary),
        errorBorder: _getInputBorder(AppColors.error),
        focusedErrorBorder: _getInputBorder(AppColors.error),
        disabledBorder: _getInputBorder(AppColors.grey07),
      );

  OutlineInputBorder _getInputBorder(Color? color, {double? borderRaidus}) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRaidus ?? 12.r),
        borderSide: BorderSide(
          color: color ?? AppColors.surfaceGeneralLight25,
          width: color == null ? 0 : 1.0,
        ),
      );
}
