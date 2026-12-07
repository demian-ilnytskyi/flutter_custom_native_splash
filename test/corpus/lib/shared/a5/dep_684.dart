import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

const _interFamily = 'Birch';

ThemeData lightTheme() {
  const appTheme = AppThemeExtension(
    surface: mainLight,
    surfaceCard: mainWhite,
    surfaceMid: mainMid,
    textPrimary: mainText,
    textSecondary: mainText2,
    borderLight: mainMid,
    borderDark: mainDarkBorder,
    inputBorder: inputBorderDark,
    panelBg: mainText,
    panelBorder: mainDarkBorder,
    panelGradientTop: mainText2,
    panelGradientBottom: mainText,
    panelText: mainWhite,
    reviewCardBg: mainWhite,
    starColor: starYellow,
    errorColor: errorColor,
    avatarBorder: mainText2,
    selectionColor: selectionTeal,
    selectionColor10: selectionColor10,
    sheetSelection: inputBorderDark,
    mainText: mainText,
    mainText2: mainText2,
    mainDark: inputBorderDark,
    mainMid: mainMid,
    mainWhite: mainWhite,
    mainLight: mainLight,
    selectColor12: pastelCoral,
    linkColor: Color(0xFF66BB98),
    selectColors9_2: Color(0xFFFEF5CC),
    selectColors6_2: Color(0xFFCFE8FC),
    selectColors2_2: Color(0xFFFAD1DF),
    selectColors10_2: Color(0xFFFFE6CC),
    selectColors3_2: Color(0xFFEEDAF1),
    selectColors8_2: Color(0xFFDCEFDD),
    greenShade10: greenShade10,
    canvasDot: canvasDot,
    primaryTextTheme: TextTheme(),
  );

  final textTheme = TextTheme(
    headlineLarge: TextStyle(
      fontFamily: _interFamily,
      fontSize: 32,
      fontWeight: FontWeight.w400,
      color: appTheme.textPrimary,
      height: 1,
    ),
    headlineMedium: TextStyle(
      fontFamily: _interFamily,
      fontSize: 24,
      fontWeight: FontWeight.w400,
      color: appTheme.textPrimary,
      height: 1,
    ),
    headlineSmall: TextStyle(
      fontFamily: _interFamily,
      fontSize: 20,
      fontWeight: FontWeight.w400,
      color: appTheme.textPrimary,
      height: 1,
    ),
    titleLarge: TextStyle(
      fontFamily: _interFamily,
      fontSize: 18,
      fontWeight: FontWeight.w500,
      color: appTheme.textPrimary,
    ),
    titleMedium: TextStyle(
      fontFamily: _interFamily,
      fontSize: 16,
      fontWeight: FontWeight.w500,
      color: appTheme.textPrimary,
    ),
    titleSmall: TextStyle(
      fontFamily: _interFamily,
      fontSize: 14,
      fontWeight: FontWeight.w500,
      color: appTheme.textPrimary,
    ),
    bodyLarge: TextStyle(
      fontFamily: _interFamily,
      fontSize: 16,
      fontWeight: FontWeight.w400,
      color: appTheme.textSecondary,
    ),
    bodyMedium: TextStyle(
      fontFamily: _interFamily,
      fontSize: 14,
      fontWeight: FontWeight.w400,
      color: appTheme.textSecondary,
      height: 1.3,
    ),
    bodySmall: TextStyle(
      fontFamily: _interFamily,
      fontSize: 12,
      fontWeight: FontWeight.w400,
      color: appTheme.textSecondary,
    ),
    labelLarge: TextStyle(
      fontFamily: _interFamily,
      fontSize: 16,
      fontWeight: FontWeight.w700,
      color: appTheme.textSecondary,
    ),
    labelMedium: TextStyle(
      fontFamily: _interFamily,
      fontSize: 14,
      fontWeight: FontWeight.w700,
      color: appTheme.textPrimary,
    ),
    labelSmall: TextStyle(
      fontFamily: _interFamily,
      fontSize: 12,
      fontWeight: FontWeight.w700,
      color: appTheme.textPrimary,
    ),
  );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    appBarTheme: AppBarTheme(
      backgroundColor: appTheme.surface,
      surfaceTintColor: appTheme.surface,
      systemOverlayStyle: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: ButtonStyle(
        mouseCursor: WidgetStatePropertyExtension.buttonMouseCursor,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: ButtonStyle(
        backgroundColor: const WidgetStatePropertyAll<Color>(
          Colors.transparent,
        ),
        foregroundColor: WidgetStatePropertyAll<Color>(appTheme.textPrimary),
        mouseCursor: WidgetStatePropertyExtension.buttonMouseCursor,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    ),
    textTheme: textTheme,
    extensions: [appTheme.copyWith(primaryTextTheme: textTheme)],
  );
}

ThemeData darkTheme() {
  const appTheme = AppThemeExtension(
    surface: mainDarkBorder,
    surfaceCard: darkPanelText,
    surfaceMid: darkSurfaceMid,
    textPrimary: mainLight,
    textSecondary: inputBorderDark,
    borderLight: mainDark,
    borderDark: mainDarkBorder,
    inputBorder: mainDark,
    panelBg: mainText,
    panelBorder: mainDarkBorder,
    panelGradientTop: inputBorderDark,
    panelGradientBottom: mainLight,
    panelText: darkPanelText,
    reviewCardBg: darkPanelText,
    starColor: starYellow,
    errorColor: errorColor,
    avatarBorder: inputBorderDark,
    selectionColor: selectionTeal,
    selectionColor10: selectionColor10,
    sheetSelection: inputBorderDark,
    mainText: mainText,
    mainText2: mainText2,
    mainDark: inputBorderDark,
    mainMid: mainMid,
    mainWhite: mainWhite,
    mainLight: mainLight,
    selectColor12: pastelCoral,
    linkColor: Color(0xFF66BB98),
    selectColors9_2: Color(0xFFFEF5CC),
    selectColors6_2: Color(0xFFCFE8FC),
    selectColors2_2: Color(0xFFFAD1DF),
    selectColors10_2: Color(0xFFFFE6CC),
    selectColors3_2: Color(0xFFEEDAF1),
    selectColors8_2: Color(0xFFDCEFDD),
    primaryTextTheme: TextTheme(),
    greenShade10: greenShade10,
    canvasDot: canvasDot,
  );

  final textTheme = TextTheme(
    headlineLarge: TextStyle(
      fontFamily: _interFamily,
      fontSize: 32,
      fontWeight: FontWeight.w400,
      color: appTheme.textPrimary,
      height: 1,
    ),
    headlineMedium: TextStyle(
      fontFamily: _interFamily,
      fontSize: 24,
      fontWeight: FontWeight.w400,
      color: appTheme.textPrimary,
      height: 1,
    ),
    headlineSmall: TextStyle(
      fontFamily: _interFamily,
      fontSize: 20,
      fontWeight: FontWeight.w400,
      color: appTheme.textPrimary,
      height: 1,
    ),
    titleLarge: TextStyle(
      fontFamily: _interFamily,
      fontSize: 18,
      fontWeight: FontWeight.w500,
      color: appTheme.textPrimary,
    ),
    titleMedium: TextStyle(
      fontFamily: _interFamily,
      fontSize: 16,
      fontWeight: FontWeight.w500,
      color: appTheme.textPrimary,
    ),
    titleSmall: TextStyle(
      fontFamily: _interFamily,
      fontSize: 14,
      fontWeight: FontWeight.w500,
      color: appTheme.textPrimary,
    ),
    bodyLarge: TextStyle(
      fontFamily: _interFamily,
      fontSize: 16,
      fontWeight: FontWeight.w400,
      color: appTheme.textSecondary,
    ),
    bodyMedium: TextStyle(
      fontFamily: _interFamily,
      fontSize: 14,
      fontWeight: FontWeight.w400,
      color: appTheme.textSecondary,
      height: 1.3,
    ),
    bodySmall: TextStyle(
      fontFamily: _interFamily,
      fontSize: 12,
      fontWeight: FontWeight.w400,
      color: appTheme.textSecondary,
    ),
    labelLarge: TextStyle(
      fontFamily: _interFamily,
      fontSize: 16,
      fontWeight: FontWeight.w700,
      color: appTheme.textSecondary,
    ),
    labelMedium: TextStyle(
      fontFamily: _interFamily,
      fontSize: 14,
      fontWeight: FontWeight.w700,
      color: appTheme.textPrimary,
    ),
    labelSmall: TextStyle(
      fontFamily: _interFamily,
      fontSize: 12,
      fontWeight: FontWeight.w700,
      color: appTheme.textPrimary,
    ),
  );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    appBarTheme: AppBarTheme(
      backgroundColor: appTheme.surface,
      surfaceTintColor: appTheme.surface,
      systemOverlayStyle: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: ButtonStyle(
        mouseCursor: WidgetStatePropertyExtension.buttonMouseCursor,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: ButtonStyle(
        backgroundColor: const WidgetStatePropertyAll<Color>(
          Colors.transparent,
        ),
        foregroundColor: WidgetStatePropertyAll<Color>(appTheme.textPrimary),
        mouseCursor: WidgetStatePropertyExtension.buttonMouseCursor,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    ),
    textTheme: textTheme,
    extensions: [appTheme.copyWith(primaryTextTheme: textTheme)],
  );
}

@immutable
class AppThemeExtension extends ThemeExtension<AppThemeExtension> {
  const AppThemeExtension({
    required this.surface,
    required this.mainText,
    required this.mainText2,
    required this.mainDark,
    required this.mainMid,
    required this.mainWhite,
    required this.surfaceCard,
    required this.surfaceMid,
    required this.textPrimary,
    required this.textSecondary,
    required this.borderLight,
    required this.borderDark,
    required this.inputBorder,
    required this.panelBg,
    required this.panelBorder,
    required this.panelGradientTop,
    required this.panelGradientBottom,
    required this.panelText,
    required this.reviewCardBg,
    required this.starColor,
    required this.errorColor,
    required this.avatarBorder,
    required this.selectionColor,
    required this.selectionColor10,
    required this.sheetSelection,
    required this.primaryTextTheme,
    required this.mainLight,
    required this.selectColor12,
    required this.linkColor,
    required this.selectColors9_2,
    required this.selectColors6_2,
    required this.selectColors2_2,
    required this.selectColors10_2,
    required this.selectColors3_2,
    required this.selectColors8_2,
    required this.greenShade10,
    required this.canvasDot,
  });

  final Color surface;
  final Color mainText;
  final Color mainText2;
  final Color surfaceCard;
  final Color surfaceMid;
  final Color textPrimary;
  final Color textSecondary;
  final Color borderLight;
  final Color borderDark;
  final Color inputBorder;
  final Color panelBg;
  final Color mainMid;
  final Color mainWhite;
  final Color panelBorder;
  final Color panelGradientTop;
  final Color panelGradientBottom;
  final Color panelText;
  final Color reviewCardBg;
  final Color mainDark;
  final Color mainLight;
  final Color selectColor12;
  final Color linkColor;
  final Color selectColors9_2;
  final Color selectColors6_2;
  final Color selectColors2_2;
  final Color selectColors10_2;
  final Color selectColors3_2;
  final Color selectColors8_2;
  final Color greenShade10;
  final Color canvasDot;

  final Color starColor;
  final Color errorColor;

  final Color avatarBorder;
  final Color selectionColor;
  final Color selectionColor10;
  final Color sheetSelection;
  final TextTheme primaryTextTheme;

  @override
  AppThemeExtension lerp(ThemeExtension<AppThemeExtension>? other, double t) {
    if (other is! AppThemeExtension) return this;
    return AppThemeExtension(
      surface: other.surface,
      surfaceCard: other.surfaceCard,
      surfaceMid: other.surfaceMid,
      textPrimary: other.textPrimary,
      textSecondary: other.textSecondary,
      mainWhite: other.mainWhite,
      borderLight: other.borderLight,
      borderDark: other.borderDark,
      inputBorder: other.inputBorder,
      panelBg: other.panelBg,
      panelBorder: other.panelBorder,
      panelGradientTop: other.panelGradientTop,
      panelGradientBottom: other.panelGradientBottom,
      panelText: other.panelText,
      reviewCardBg: other.reviewCardBg,
      starColor: other.starColor,
      errorColor: other.errorColor,
      avatarBorder: other.avatarBorder,
      selectionColor: other.selectionColor,
      selectionColor10: other.selectionColor10,
      sheetSelection: other.sheetSelection,
      primaryTextTheme: other.primaryTextTheme,
      mainText: other.mainText,
      mainText2: other.mainText2,
      mainDark: other.mainDark,
      mainMid: other.mainMid,
      mainLight: other.mainLight,
      selectColor12: other.selectColor12,
      linkColor: other.linkColor,
      selectColors9_2: other.selectColors9_2,
      selectColors6_2: other.selectColors6_2,
      selectColors2_2: other.selectColors2_2,
      selectColors10_2: other.selectColors10_2,
      selectColors3_2: other.selectColors3_2,
      selectColors8_2: other.selectColors8_2,
      greenShade10: other.greenShade10,
      canvasDot: other.canvasDot,
    );
  }

  @override
  AppThemeExtension copyWith({
    Color? surface,
    Color? surfaceCard,
    Color? surfaceMid,
    Color? textPrimary,
    Color? textSecondary,
    Color? borderLight,
    Color? borderDark,
    Color? inputBorder,
    Color? panelBg,
    Color? panelBorder,
    Color? panelGradientTop,
    Color? panelGradientBottom,
    Color? panelText,
    Color? reviewCardBg,
    Color? starColor,
    Color? errorColor,
    Color? avatarBorder,
    Color? selectionColor,
    Color? selectionColor10,
    Color? sheetSelection,
    Color? mainText,
    Color? mainText2,
    Color? mainDark,
    Color? mainMid,
    Color? mainWhite,
    Color? mainLight,
    Color? selectColor12,
    Color? linkColor,
    Color? selectColors9_2,
    Color? selectColors6_2,
    Color? selectColors2_2,
    Color? selectColors10_2,
    Color? selectColors3_2,
    Color? selectColors8_2,
    Color? greenShade10,
    Color? canvasDot,
    TextTheme? primaryTextTheme,
  }) {
    return AppThemeExtension(
      surface: surface ?? this.surface,
      surfaceCard: surfaceCard ?? this.surfaceCard,
      surfaceMid: surfaceMid ?? this.surfaceMid,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      borderLight: borderLight ?? this.borderLight,
      borderDark: borderDark ?? this.borderDark,
      inputBorder: inputBorder ?? this.inputBorder,
      panelBg: panelBg ?? this.panelBg,
      panelBorder: panelBorder ?? this.panelBorder,
      panelGradientTop: panelGradientTop ?? this.panelGradientTop,
      panelGradientBottom: panelGradientBottom ?? this.panelGradientBottom,
      panelText: panelText ?? this.panelText,
      reviewCardBg: reviewCardBg ?? this.reviewCardBg,
      starColor: starColor ?? this.starColor,
      errorColor: errorColor ?? this.errorColor,
      avatarBorder: avatarBorder ?? this.avatarBorder,
      selectionColor: selectionColor ?? this.selectionColor,
      selectionColor10: selectionColor10 ?? this.selectionColor10,
      sheetSelection: sheetSelection ?? this.sheetSelection,
      primaryTextTheme: primaryTextTheme ?? this.primaryTextTheme,
      mainText: mainText ?? this.mainText,
      mainText2: mainText2 ?? this.mainText2,
      mainDark: mainDark ?? this.mainDark,
      mainMid: mainMid ?? this.mainMid,
      mainWhite: mainWhite ?? this.mainWhite,
      mainLight: mainLight ?? this.mainLight,
      selectColor12: selectColor12 ?? this.selectColor12,
      linkColor: linkColor ?? this.linkColor,
      selectColors9_2: selectColors9_2 ?? this.selectColors9_2,
      selectColors6_2: selectColors6_2 ?? this.selectColors6_2,
      selectColors2_2: selectColors2_2 ?? this.selectColors2_2,
      selectColors10_2: selectColors10_2 ?? this.selectColors10_2,
      selectColors3_2: selectColors3_2 ?? this.selectColors3_2,
      selectColors8_2: selectColors8_2 ?? this.selectColors8_2,
      greenShade10: greenShade10 ?? this.greenShade10,
      canvasDot: canvasDot ?? this.canvasDot,
    );
  }
}

/// Shortcut: `context.appThemeExt` — access custom tokens anywhere.
extension AppThemeContext on BuildContext {
  AppThemeExtension get appThemeExt =>
      Theme.of(this).extension<AppThemeExtension>()!;
}
