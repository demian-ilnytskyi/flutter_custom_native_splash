import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class AppThemeCourchevel {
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
      primary: AppColorsCourchevel.primary,
      onPrimary: AppColorsCourchevel.white,
      secondary: AppColorsCourchevel.white,
      onSecondary: AppColorsCourchevel.black,
      error: AppColorsCourchevel.error,
      onError: AppColorsCourchevel.white,
      surface: AppColorsCourchevel.white,
      onSurface: AppColorsCourchevel.black,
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
    scaffoldBackgroundColor: AppColorsCourchevel.white,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColorsCourchevel.brandDark,
      elevation: 0.0,
      systemOverlayStyle: SystemUiOverlayStyle.light,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      dragHandleSize: const Size(56.0, 4.0),
      dragHandleColor: AppColorsCourchevel.grey08,
      backgroundColor: AppColorsCourchevel.white,
      surfaceTintColor: AppColorsCourchevel.grey08,
      modalBackgroundColor: AppColorsCourchevel.white,
      modalBarrierColor: AppColorsCourchevel.overlay65,
    ),
    dialogTheme: DialogThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24.0),
      ),
      backgroundColor: AppColorsCourchevel.white,
      elevation: 0.0,
      titleTextStyle: AppTextStyles.headlineMedium,
      contentTextStyle:
          AppTextStyles.bodyMedium.copyWith(color: AppColorsCourchevel.grey09),
    ),
  );
}
