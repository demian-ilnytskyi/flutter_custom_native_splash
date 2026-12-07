import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'dep_9.dart';

class AppTextStyles {
  static const fontFamily = 'Jade riv';

  static final bodyLarge = TextStyle(
    // fontFamily: fontFamily,
    fontWeight: FontWeight.w400,
    fontSize: 15.0.sp,
    height: 22.0 / 15.0,
    color: AppColors.textPrimary,
  );

  static final titleLarge = TextStyle(
    fontFamily: fontFamily,
    fontWeight: FontWeight.w600,
    fontSize: 22.0.sp,
    height: 28.0 / 22.0,
    color: AppColors.textPrimary,
  );

  static final headlineLarge = TextStyle(
    fontFamily: fontFamily,
    fontWeight: FontWeight.w600,
    fontSize: 32.0.sp,
    height: 43.0 / 32.0,
    color: AppColors.textPrimary,
  );

  static final displayLarge = TextStyle(
    fontFamily: fontFamily,
    fontWeight: FontWeight.w700,
    fontSize: 57.0.sp,
    height: 77.0 / 57.0,
    color: AppColors.textPrimary,
  );

  static final labelLarge = TextStyle(
    fontFamily: fontFamily,
    fontWeight: FontWeight.w600,
    fontSize: 16.0.sp,
    height: 24.0 / 16.0,
    color: AppColors.textPrimary,
  );

  static final bodyMedium = bodyLarge.copyWith(
    fontSize: 14.0.sp,
    height: 16.0 / 14.0,
    color: AppColors.textPrimary,
  );

  static final bodySmall = bodyLarge.copyWith(
    fontSize: 12.0.sp,
    height: 14.0 / 12.0,
    color: AppColors.textPrimary,
  );

  static final titleMedium = titleLarge.copyWith(
    fontSize: 16.0.sp,
    height: 22.0 / 16.0,
    color: AppColors.textPrimary,
  );

  static final titleSmall = titleLarge.copyWith(
    fontSize: 14.0.sp,
    height: 20.0 / 14.0,
    color: AppColors.textPrimary,
  );

  static final headlineMedium = headlineLarge.copyWith(
    fontSize: 28.0.sp,
    height: 36.0 / 28.0,
    color: AppColors.textPrimary,
  );

  static final headlineSmall = headlineLarge.copyWith(
    fontSize: 24.0.sp,
    height: 32.0 / 24.0,
    color: AppColors.textPrimary,
  );

  static final displayMedium = displayLarge.copyWith(
    fontSize: 45.0.sp,
    height: 61.0 / 45.0,
    color: AppColors.textPrimary,
  );

  static final displaySmall = displayLarge.copyWith(
    fontSize: 36.0.sp,
    height: 49.0 / 36.0,
    color: AppColors.textPrimary,
  );

  static final labelMedium = labelLarge.copyWith(
    fontSize: 14.0.sp,
    height: 18.0 / 14.0,
    color: AppColors.textPrimary,
  );

  static final labelSmall = labelLarge.copyWith(
    fontSize: 12.0.sp,
    height: 16.0 / 12.0,
    color: AppColors.textPrimary,
  );

  /// Style for H1.
  ///
  /// **Properties:**
  /// - `fontSize`: 32
  /// - `fontWeight`: `FontWeight.w400` (Regular)
  /// - `height`: 1.2 (120%)
  static final TextStyle h1 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 32.sp,
    fontWeight: FontWeight.w400,
    height: 1.2,
    color: AppColors.textPrimary,
  );

  /// Style for H2.
  ///
  /// **Properties:**
  /// - `fontSize`: 28
  /// - `fontWeight`: `FontWeight.w400` (Regular)
  /// - `height`: 1.2 (120%)
  static final TextStyle h2 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 28.sp,
    fontWeight: FontWeight.w600,
    height: 1.2,
    color: AppColors.textPrimary,
  );

  /// Style for H3.
  ///
  /// **Properties:**
  /// - `fontSize`: 24
  /// - `fontWeight`: `FontWeight.w500` (Medium)
  /// - `height`: 1.2 (120%)
  static final TextStyle h3 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 24.sp,
    fontWeight: FontWeight.w500,
    height: 1.2,
    color: AppColors.textPrimary,
  );

  /// Style for H4.
  ///
  /// **Properties:**
  /// - `fontSize`: 20
  /// - `fontWeight`: `FontWeight.w500` (Medium)
  /// - `height`: 1.2 (120%)
  static final TextStyle h4 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 20.sp,
    fontWeight: FontWeight.w500,
    height: 1.2,
    color: AppColors.textPrimary,
  );

  /// Style for Body L.
  ///
  /// **Properties:**
  /// - `fontSize`: 18
  /// - `fontWeight`: `FontWeight.w400` (Regular)
  /// - `height`: 1.4 (140%)
  static final TextStyle bodyL = TextStyle(
    fontFamily: fontFamily,
    fontSize: 18.sp,
    fontWeight: FontWeight.w400,
    height: 1.4,
    color: AppColors.textPrimary,
  );

  /// Style for Body L - Medium.
  ///
  /// **Properties:**
  /// - `fontSize`: 18
  /// - `fontWeight`: `FontWeight.w500` (Medium)
  /// - `height`: 1.4 (140%)
  static final TextStyle bodyLMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: 18.sp,
    fontWeight: FontWeight.w500,
    height: 1.4,
    color: AppColors.textPrimary,
  );

  /// Style for Body L - Semibold.
  ///
  /// **Properties:**
  /// - `fontSize`: 18
  /// - `fontWeight`: `FontWeight.w600` (Semibold)
  /// - `height`: 1.4 (140%)
  static final TextStyle bodyLSemibold = TextStyle(
    fontFamily: fontFamily,
    fontSize: 18.sp,
    fontWeight: FontWeight.w600,
    height: 1.4,
    color: AppColors.textPrimary,
  );

  /// Style for Body M.
  ///
  /// **Properties:**
  /// - `fontSize`: 16
  /// - `fontWeight`: `FontWeight.w400` (Regular)
  /// - `height`: 1.4 (140%)
  static final TextStyle bodyM = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16.sp,
    fontWeight: FontWeight.w400,
    height: 1.4,
    color: AppColors.textPrimary,
  );

  /// Style for Body M - Medium.
  ///
  /// **Properties:**
  /// - `fontSize`: 16
  /// - `fontWeight`: `FontWeight.w500` (Medium)
  /// - `height`: 1.4 (140%)
  static final TextStyle bodyMMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16.sp,
    fontWeight: FontWeight.w500,
    height: 1.4,
    color: AppColors.textPrimary,
  );

  /// Style for Body M - Label.
  ///
  /// **Properties:**
  /// - `fontSize`: 16
  /// - `fontWeight`: `FontWeight.w500` (Medium)
  /// - `height`: 1.0 (100%)
  static final TextStyle bodyMLabel = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16.sp,
    fontWeight: FontWeight.w500,
    height: 1.0,
    color: AppColors.textPrimary,
  );

  /// Style for Body M - Semibold.
  ///
  /// **Properties:**
  /// - `fontSize`: 16
  /// - `fontWeight`: `FontWeight.w600` (Semibold)
  /// - `height`: 1.4 (140%)
  static final TextStyle bodyMSemibold = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16.sp,
    fontWeight: FontWeight.w600,
    height: 1.4,
    color: AppColors.textPrimary,
  );

  /// Style for Body S.
  ///
  /// **Properties:**
  /// - `fontSize`: 14
  /// - `fontWeight`: `FontWeight.w400` (Regular)
  /// - `height`: 1.4 (140%)
  static final TextStyle bodyS = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14.sp,
    fontWeight: FontWeight.w400,
    height: 1.4,
    color: AppColors.textPrimary,
  );

  /// Style for Body S - Medium.
  ///
  /// **Properties:**
  /// - `fontSize`: 14
  /// - `fontWeight`: `FontWeight.w500` (Medium)
  /// - `height`: 1.4 (140%)
  static final TextStyle bodySMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14.sp,
    fontWeight: FontWeight.w500,
    height: 1.4,
    color: AppColors.textPrimary,
  );

  static final TextStyle bottomBarText = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14.sp,
    fontWeight: FontWeight.w500,
    height: 1.57,
    color: AppColors.textPrimary,
  );

  /// Style for Body S - Semibold.
  ///
  /// **Properties:**
  /// - `fontSize`: 14
  /// - `fontWeight`: `FontWeight.w600` (Semibold)
  /// - `height`: 1.4 (140%)
  static final TextStyle bodySSemibold = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14.sp,
    fontWeight: FontWeight.w600,
    height: 1.4,
    color: AppColors.textPrimary,
  );

  /// Style for Body XS - Medium.
  ///
  /// **Properties:**
  /// - `fontSize`: 12
  /// - `fontWeight`: `FontWeight.w500` (Medium)
  /// - `height`: 1.4 (140%)
  static final TextStyle bodyXSMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12.sp,
    fontWeight: FontWeight.w500,
    height: 1.4,
    color: AppColors.textPrimary,
  );

  /// Style for Body XS - Semibold.
  ///
  /// **Properties:**
  /// - `fontSize`: 12
  /// - `fontWeight`: `FontWeight.w600` (Semibold)
  /// - `height`: 1.4 (140%)
  static final TextStyle bodyXSSemibold = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12.sp,
    fontWeight: FontWeight.w600,
    height: 1.4,
    color: AppColors.textPrimary,
  );

  /// Style for Body XS - Semibold (Caps).
  ///
  /// **Note:** Text should be transformed to uppercase.
  ///
  /// **Properties:**
  /// - `fontSize`: 12
  /// - `fontWeight`: `FontWeight.w600` (Semibold)
  /// - `height`: 1.4 (140%)
  static final TextStyle bodyXSSemiboldCaps = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12.sp,
    fontWeight: FontWeight.w600,
    height: 1.4,
    color: AppColors.textPrimary,
  );

  /// Style for Body XS - Bold (Caps).
  ///
  /// **Note:** Text should be transformed to uppercase.
  ///
  /// **Properties:**
  /// - `fontSize`: 12
  /// - `fontWeight`: `FontWeight.w700` (Bold)
  /// - `height`: 1.4 (140%)
  static final TextStyle bodyXSBoldCaps = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12.sp,
    fontWeight: FontWeight.w700,
    height: 1.4,
    color: AppColors.textPrimary,
  );
}
