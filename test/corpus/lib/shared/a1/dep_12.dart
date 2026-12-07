import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

class AppThemeChamonix {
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
      primary: AppColorsChamonix.primary,
      onPrimary: AppColorsChamonix.white,
      secondary: AppColorsChamonix.white,
      onSecondary: AppColorsChamonix.black,
      error: AppColorsChamonix.error,
      onError: AppColorsChamonix.white,
      surface: AppColorsChamonix.white,
      onSurface: AppColorsChamonix.black,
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
    scaffoldBackgroundColor: AppColorsChamonix.white,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0.0,
      systemOverlayStyle: SystemUiOverlayStyle.dark,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      dragHandleSize: const Size(56.0, 4.0),
      dragHandleColor: AppColorsChamonix.grey08,
      backgroundColor: AppColorsChamonix.white,
      surfaceTintColor: AppColorsChamonix.grey08,
      modalBackgroundColor: AppColorsChamonix.white,
      modalBarrierColor: AppColorsChamonix.overlay65,
    ),
    dialogTheme: DialogThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24.0),
      ),
      backgroundColor: AppColorsChamonix.white,
      elevation: 0.0,
      titleTextStyle: AppTextStyles.headlineMedium,
      contentTextStyle:
          AppTextStyles.bodyMedium.copyWith(color: AppColorsChamonix.grey09),
    ),
  );
}
