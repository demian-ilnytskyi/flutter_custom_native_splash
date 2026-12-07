import 'package:flutter/material.dart';
import 'empty_stub.dart';

/// A helper class for managing text styles in the application
class TextStyleHelper {
  TextStyleHelper._();
  static TextStyleHelper? _instance;

  // ignore: prefer_constructors_over_static_methods
  static TextStyleHelper get instance {
    _instance ??= TextStyleHelper._();
    return _instance!;
  }

  // Display Styles
  // Large text styles typically used for headers and hero elements

  TextStyle get display64BoldQuicksand => TextStyle(
        fontSize: 64,
        fontWeight: FontWeight.w700,
        color: appTheme.teal_300,
      );

  // Headline Styles
  // Medium-large text styles for section headers

  TextStyle get headline32BoldOpenSans => TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        color: appTheme.white_A700,
      );

  TextStyle get headline24SemiBoldOpenSans => TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        color: appTheme.blackCustom,
      );

  TextStyle get headline24ExtraBoldOpenSans => TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w800,
        color: appTheme.black_900,
      );

  TextStyle get headline24RegularInter => TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w400,
        color: appTheme.gray_800_01,
      );

  TextStyle get headline24BoldOpenSans => TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        color: appTheme.white_A700,
      );

  TextStyle get headline24SemiBold => TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        color: appTheme.blackCustom,
      );

  // Title Styles
  // Medium text styles for titles and subtitles

  TextStyle get title23SemiBoldLivvic => TextStyle(
        fontSize: 23,
        fontWeight: FontWeight.w600,
        color: appTheme.white_A700,
      );

  TextStyle get title22SemiBoldLivvic => TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        color: appTheme.black_900,
      );

  TextStyle get title20BoldOpenSans => TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: appTheme.black_900,
      );

  TextStyle get title20SemiBoldLivvic => TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: appTheme.black_900,
      );

  TextStyle get title20SemiBoldOpenSans => TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: appTheme.gray_700,
      );

  TextStyle get title20RegularRoboto =>
      const TextStyle(fontSize: 20, fontWeight: FontWeight.w400);

  TextStyle get title20OpenSans =>
      TextStyle(fontSize: 20, color: appTheme.teal_300_01);

  TextStyle get title20BoldLivvic => TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: appTheme.white_A700,
      );

  TextStyle get title18BoldOpenSans => TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: appTheme.black_900,
      );

  TextStyle get title18RegularInter => TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w400,
        color: appTheme.gray_800_01,
      );

  TextStyle get title18SemiBold =>
      const TextStyle(fontSize: 18, fontWeight: FontWeight.w600);

  TextStyle get title18SemiBoldLivvic => TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: appTheme.blackCustom,
      );

  TextStyle get title16SemiBoldOpenSans => TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: appTheme.blue_gray_900,
      );

  TextStyle get title16BlackLivvic => TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w900,
        color: appTheme.teal_300,
      );

  TextStyle get title16SemiBoldLivvic => TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: appTheme.black_900,
      );

  TextStyle get title16RegularOpenSans => TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: appTheme.color664A4A,
      );

  TextStyle get title16Livvic =>
      TextStyle(fontSize: 16, color: appTheme.blackCustom);

  TextStyle get title16BoldOpenSans => TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: appTheme.gray_700,
      );

  TextStyle get title16MediumLivvic => TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: appTheme.teal_300,
      );

  // Body Styles
  // Standard text styles for body content

  TextStyle get body15RegularLivvic =>
      const TextStyle(fontSize: 15, fontWeight: FontWeight.w400);

  TextStyle get body15BlackLivvic => TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w900,
        color: appTheme.blackCustom,
      );

  TextStyle get body14RegularOpenSans => TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: appTheme.blue_gray_900,
      );

  TextStyle get body14MediumLivvic => TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: appTheme.black_900,
      );

  TextStyle get body14RegularLivvic => TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: appTheme.black_900,
      );

  TextStyle get body14SemiBoldLivvic =>
      const TextStyle(fontSize: 14, fontWeight: FontWeight.w600);

  TextStyle get body13RegularLivvic => TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        color: appTheme.black_900,
      );

  TextStyle get body15RegularOpenSans => TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        color: appTheme.color7F0000,
      );

  TextStyle get body15SemiBoldLivvic =>
      const TextStyle(fontSize: 15, fontWeight: FontWeight.w600);

  TextStyle get body15BoldOpenSans => TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: appTheme.red_A700,
      );

  TextStyle get body15MediumLivvic =>
      const TextStyle(fontSize: 15, fontWeight: FontWeight.w500);

  TextStyle get body15ExtraBoldOpenSans => TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w800,
        color: appTheme.black_900,
      );

  TextStyle get body15SemiBoldOpenSans => TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: appTheme.gray_700,
      );

  TextStyle get body15OpenSans =>
      TextStyle(fontSize: 15, color: appTheme.colorFF9E9E);

  TextStyle get body14Livvic =>
      TextStyle(fontSize: 14, color: appTheme.grey600);

  TextStyle get body14SemiBoldOpenSans => TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: appTheme.blue_gray_900,
      );

  TextStyle get body14LightOpenSans => TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w300,
        color: appTheme.gray_800,
      );

  TextStyle get body14BlackLivvic => TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w900,
        color: appTheme.black_900,
      );

  TextStyle get body14LightLivvic => TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w300,
        color: appTheme.black_900,
      );

  TextStyle get body14BoldLivvic => TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: appTheme.black_900,
      );

  TextStyle get body13LightLivvic => TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w300,
        color: appTheme.blue_gray_600,
      );

  TextStyle get body12 => const TextStyle(fontSize: 12);

  TextStyle get body12SemiBoldLivvic =>
      const TextStyle(fontSize: 12, fontWeight: FontWeight.w600);

  TextStyle get body12Livvic =>
      TextStyle(fontSize: 12, color: appTheme.grey600);

  TextStyle get body12LightLivvic => TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w300,
        color: appTheme.black_900,
      );

  TextStyle get body12RegularOpenSans => TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: appTheme.colorCC6969,
      );

  TextStyle get body12RegularLivvic => TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: appTheme.blue_gray_600,
      );

  TextStyle get body12RegularInter => TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: appTheme.red_A700_02,
      );

  // Label Styles
  // Small text styles for labels, captions, and hints

  TextStyle get label11RegularOpenSans => TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w400,
        color: appTheme.gray_700,
      );

  TextStyle get label11SemiBoldLivvic => TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: appTheme.white_A700,
      );

  TextStyle get label10RegularOpenSans => TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w400,
        color: appTheme.gray_700,
      );

  TextStyle get label11LightLivvic => TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w300,
        color: appTheme.gray_700,
      );

  TextStyle get label10SemiBoldLivvic => TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w600,
        color: appTheme.black_900,
      );

  TextStyle get label10LightOpenSans => TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w300,
        color: appTheme.black_900,
      );

  TextStyle get label10RegularLivvic => TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w400,
        color: appTheme.black_900,
      );

  TextStyle get label10Regular => TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w400,
        color: appTheme.gray_700,
      );

  // Other Styles
  // Miscellaneous text styles without specified font size

  TextStyle get textStyle9 => const TextStyle();

  TextStyle get bodyTextSemiBold =>
      const TextStyle(fontWeight: FontWeight.w600);

  TextStyle get bodyTextBold => const TextStyle(fontWeight: FontWeight.w700);

  TextStyle get bodyTextRegularLivvic =>
      const TextStyle(fontWeight: FontWeight.w400);
}
