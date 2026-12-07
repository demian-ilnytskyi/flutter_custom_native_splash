import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class AppThemeitem9 {
  // Flushbar
  static const flushbarMargin =
      EdgeInsets.symmetric(horizontal: 16.0, vertical: 32.0);
  static const flushbarPadding =
      EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0);
  static const flushbarBorderRadius = BorderRadius.all(Radius.circular(8.0));

  //Buttons
  static const largeButtonHeight = 56.0;
  static const mediumButtonHeight = 48.0;
  static const smallButtonHeight = 40.0;
  static const buttonLIconSize = 20.0;

  static const appBarElevation = 0.0;
  static const bottomNavigationBarElevation = 0.0;

  // Form elements
  static const buttonRadius = BorderRadius.all(Radius.circular(16.0));
  static const inputRadius = BorderRadius.all(Radius.circular(16.0));

  // Dialogs
  static const dialogInsetPadding = EdgeInsets.all(24.0);
  static const dialogInnerPadding = EdgeInsets.all(16.0);
  static const defaultPagePadding = dialogInsetPadding;

  final appThemeData = ThemeData(
    colorScheme: const ColorScheme(
      brightness: Brightness.light,
      primary: AppColorsitem9.primary,
      onPrimary: AppColorsitem9.white,
      secondary: AppColorsitem9.white,
      onSecondary: AppColorsitem9.black,
      error: AppColorsitem9.error,
      onError: AppColorsitem9.white,
      surface: AppColorsitem9.white,
      onSurface: AppColorsitem9.black,
    ),
    fontFamily: AppTextStyles.fontFamily,
    textTheme: TextTheme(
      bodyLarge: AppTextStyles.bodyLarge,
      bodyMedium: AppTextStyles.bodyMedium,
      bodySmall: AppTextStyles.bodySmall,
      titleLarge: AppTextStyles.titleLarge,
      titleMedium: AppTextStyles.titleMedium,
      titleSmall: AppTextStyles.titleSmall,
      headlineLarge: AppTextStyles.headlineLarge,
      headlineMedium: AppTextStyles.headlineMedium,
      headlineSmall: AppTextStyles.headlineSmall,
      displayLarge: AppTextStyles.displayLarge,
      displayMedium: AppTextStyles.displayMedium,
      displaySmall: AppTextStyles.displaySmall,
      labelLarge: AppTextStyles.labelLarge,
      labelMedium: AppTextStyles.labelMedium,
      labelSmall: AppTextStyles.labelSmall,
    ),
    scaffoldBackgroundColor: AppColorsitem9.white,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0.0,
      systemOverlayStyle: SystemUiOverlayStyle.dark,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      dragHandleSize: const Size(56.0, 4.0),
      dragHandleColor: AppColorsitem9.grey08,
      backgroundColor: AppColorsitem9.white,
      surfaceTintColor: AppColorsitem9.grey08,
      modalBackgroundColor: AppColorsitem9.white,
      modalBarrierColor: AppColorsitem9.overlay65,
    ),
    dialogTheme: DialogThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24.0),
      ),
      backgroundColor: AppColorsitem9.white,
      elevation: 0.0,
      titleTextStyle: AppTextStyles.headlineMedium,
      contentTextStyle:
          AppTextStyles.bodyMedium.copyWith(color: AppColorsitem9.grey09),
    ),
  );
}
