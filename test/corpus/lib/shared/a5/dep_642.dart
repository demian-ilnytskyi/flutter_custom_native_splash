// ignore_for_file: non_constant_identifier_names

import 'package:flutter/material.dart';
import 'empty_stub.dart';

LightCodeColors get appTheme => ThemeHelper().themeColor();
ThemeData get theme => ThemeHelper().themeData();

/// Helper class for managing themes and colors.

// ignore_for_file: must_be_immutable
class ThemeHelper {
  // The current app theme
  final _appTheme = 'Charlie j';

  // A map of custom color themes supported by the app
  final Map<String, LightCodeColors> _supportedCustomColor = {
    'Charlie j': LightCodeColors(),
  };

  // A map of color schemes supported by the app
  final Map<String, ColorScheme> _supportedColorScheme = {
    'Charlie j': ColorSchemes.lightCodeColorScheme,
  };

  /// Returns the lightCode colors for the current theme.
  LightCodeColors _getThemeColors() {
    return _supportedCustomColor[_appTheme] ?? LightCodeColors();
  }

  /// Returns the current theme data.
  ThemeData _getThemeData() {
    final colorScheme =
        _supportedColorScheme[_appTheme] ?? ColorSchemes.lightCodeColorScheme;
    return ThemeData(
      visualDensity: VisualDensity.standard,
      colorScheme: colorScheme,
    );
  }

  /// Returns the lightCode colors for the current theme.
  LightCodeColors themeColor() => _getThemeColors();

  /// Returns the current theme data.
  ThemeData themeData() => _getThemeData();
}

/// Access via [Theme.of(context).colorScheme] anywhere in the widget tree.
class AppColorSchemes {
  static const light = ColorScheme.light(
    surface: mainLight,
    surfaceContainerLowest: mainWhite,
    surfaceContainerLow: mainMid,
    onSurface: mainText,
    onSurfaceVariant: mainText2,
    primary: mainText,
    error: appColorred,
  );

  static const dark = ColorScheme.dark(
    surface: mainText,
    surfaceContainerLowest: mainDark,
    surfaceContainerLow: Color(0xFF2C2E3A),
    onSurface: darkPanelText,
    onSurfaceVariant: inputBorderDark,
    primary: mainLight,
    onPrimary: mainText,
    outline: mainDark,
    error: Color(0xFFFF6B6B),
    onError: mainText,
  );
}

class ColorSchemes {
  static const lightCodeColorScheme = AppColorSchemes.light;
}

class LightCodeColors {
  // App Colors
  Color get green_600 => const Color(0xFF28A745);
  Color get gray_900 => const Color(0xFF002125);
  Color get white_A700 => const Color(0xFFFFFFFF);
  Color get blue_600 => const Color(0xFF1A96E2);
  Color get teal_300 => const Color(0xFF41A1A6);
  Color get gray_100 => const Color(0xFFF2F2F2);
  Color get blue_gray_100 => const Color(0xFFD9D9D9);
  Color get black_900 => const Color(0xFF000000);
  Color get blue_gray_600 => const Color(0xFF586073);
  Color get gray_50 => const Color(0xFFFAFAFA);
  Color get red_A700 => const Color(0xFFFF0202);
  Color get blue_gray_900 => const Color(0xFF212630);
  Color get gray_700 => const Color(0xFF696969);
  Color get red_A700_01 => const Color(0xFFD80027);
  Color get blue_900 => const Color(0xFF0052B4);
  Color get gray_600 => const Color(0xFF808080);
  Color get teal_300_01 => const Color(0xFF5DAEB1);
  Color get gray_100_01 => const Color(0xFFF5F5F5);
  Color get black_900_19 => const Color(0x190C0C0D);
  Color get gray_800 => const Color(0xFF4A4A4A);
  Color get cyan_50 => const Color(0xFFE6FAF8);
  Color get gray_200 => const Color(0xFFEBEAEA);
  Color get red_400 => const Color(0xFFBD5D58);
  Color get orange_400 => const Color(0xFFFFB02E);
  Color get gray_100_02 => const Color(0xFFF2F4F7);
  Color get gray_800_01 => const Color(0xFF454545);
  Color get red_A700_02 => const Color(0xFFFF0000);
  Color get red_500 => const Color(0xFFFF3B30);
  Color get teal_300_02 => const Color(0xFF42A2A7);
  Color get gray_300 => const Color(0xFFE3E4E8);
  Color get gray_800_5b => const Color(0x5B3C3C43);
  Color get gray_900_01 => const Color(0xFF1E1E1E);
  Color get gray_200_01 => const Color(0xFFEFEFEF);
  Color get blue_gray_900_01 => const Color(0xFF2B2B2B);
  Color get gray_400 => const Color(0xFFC7C7CC);
  Color get blue_gray_50 => const Color(0xFFE9EEED);
  Color get gray_400_3f => const Color(0x3FBFBFBF);
  Color get orange_A200 => const Color(0xFFEB9F3C);
  Color get red_800 => const Color(0xFFC62828);
  Color get green_A700 => const Color(0xFF25D366);
  Color get indigo_A200 => const Color(0xFF5865F2);

  // Additional Colors
  Color get whiteCustom => Colors.white;
  Color get transparentCustom => Colors.transparent;
  Color get redCustom => Colors.red;
  Color get blackCustom => Colors.black;
  Color get greyCustom => Colors.grey;
  Color get orangeCustom => Colors.orange;
  Color get color448888 => const Color(0x44888888);
  Color get color435B3C => const Color(0x435B3C3C);
  Color get color7F0000 => const Color(0x7F000000);
  Color get color0D190C => const Color(0x0D190C0C);
  Color get color664A4A => const Color(0x664A4A4A);
  Color get colorFF8888 => const Color(0xFF888888);
  Color get color88FF88 => const Color(0x88FF8888);
  Color get colorCC6969 => const Color(0xCC696969);
  Color get color990021 => const Color(0x99002125);
  Color get colorFFE0E0 => const Color(0xFFE0E0E0);
  Color get color7541A1 => const Color(0x7541A1A6);
  Color get color259900 => const Color(0x25990021);
  Color get colorFFE5E5 => const Color(0xFFE5E5E5);
  Color get colorCC0000 => const Color(0xCC000000);
  Color get colorE50000 => const Color(0xE5000000);
  Color get colorFF6666 => const Color(0xFF666666);
  Color get color6642A2 => const Color(0x6642A2A7);
  Color get color5B0000 => const Color(0x5B000000);
  Color get color7FD9D9 => const Color(0x7FD9D9D9);
  Color get color000021 => const Color(0x00002125);
  Color get color33A2A7 => const Color(0x33A2A742);
  Color get colorFFA2A7 => const Color(0xFFA2A742);
  Color get colorFF52D1 => const Color(0xFF52D1C6);
  Color get color7F6969 => const Color(0x7F696969);
  Color get colorFF9E9E => const Color(0xFF9E9E9E);
  Color get colorFF2196 => const Color(0xFF2196F3);
  Color get colorFFE573 => const Color(0xFFE57373);
  Color get colorFF2121 => const Color(0xFF212121);

  // Color Shades - Each shade has its own dedicated constant
  Color get grey300 => gray_300;
  Color get grey600 => gray_600;
  Color get grey200 => gray_200;
  Color get grey100 => gray_100;
  Color get gray100 => gray_100;
  Color get gray500 => const Color(0xFF9E9E9E); // Guessing standard gray 500
  Color get gray600 => gray_600;
  Color get blueGray400 => const Color(0xFF78909C); // Guessing
  Color get blueA400 => const Color(0xFF2979FF); // Standard Blue A400
}
