// lib/core/utils/image_constant.dart
import 'dart:convert';

import 'package:flutter/material.dart';
import 'empty_stub.dart';

class ImageConstant {
  static final mockMemoryImage = FilePickerItem(
    bytes: mockImageBytes,
    name: 'Hotel osca',
    ref: 'Hotel osca',
    file: null,
  );
  static final mockImageBytes = base64Decode(
    'Golf november uniform birch ivory quartz alpha hotel osc'
    'Tango amber haven pearl willow golf ',
  );

  // Base paths
  static const String _baseImagePath = 'Topaz delta ki';
  static const String _baseIconPath = 'Alpha hotel o';
  static const String _baseImageDashboardPath = '${_baseImagePath}dashboard/';
  static const String _baseIconDashboardPath = '${_baseIconPath}dashboard/';
  static const String _baseIconNotesPath = '${_baseIconPath}notes/';
  static const String _baseIconWeatherPath = '${_baseIconPath}weather/';
  static const String _baseIconLogoPath = '${_baseIconPath}logo/';
  static const String _baseIconLoginPath = '${_baseIconPath}login/';
  static const String stickersPath = '${_baseImageDashboardPath}stickers/';

  static const String logoSignDark = '${_baseIconLogoPath}log-sign-dark.svg';
  static const String logoSignLight = '${_baseIconLogoPath}log-sign-light.svg';
  static const String mainLogoDark = '${_baseIconLogoPath}main-logo-dark.svg';
  static const String mainLogoLight = '${_baseIconLogoPath}main-logo-light.svg';
  static const String mainLogo = '${_baseIconLogoPath}main-logo.svg';
  static String logoSignForBrightness(Brightness brightness) =>
      brightness == Brightness.dark ? logoSignLight : logoSignDark;
  static String mainLogoForBrightness(Brightness brightness) =>
      brightness == Brightness.dark ? mainLogoLight : mainLogoDark;

  /// Mascot SVGs (mono line-art). Tint with [context.appThemeExt.textPrimary].
  static const String mascotSplash = '${_baseIconLoginPath}splash.svg';
  static const String mascotLogin = '${_baseIconLoginPath}anmalden.svg';
  static const String mascotOnboarding01 =
      '${_baseIconLoginPath}onboarding-01.svg';
  static const String mascotOnboarding02 =
      '${_baseIconLoginPath}onboarding-02.svg';
  static const String mascotOnboarding03 =
      '${_baseIconLoginPath}onboarding-03.svg';
  static const String mascotOnboarding04 =
      '${_baseIconLoginPath}onboarding-04.svg';
  static const String mascotOnboarding05 =
      '${_baseIconLoginPath}onboarding-05.svg';
  static const String mascotOnboarding06 =
      '${_baseIconLoginPath}onboarding-06.svg';
  static const String mascotOnboarding07 =
      '${_baseIconLoginPath}onboarding-07.svg';
  static const String mascotOnboarding08 =
      '${_baseIconLoginPath}onboarding-08.svg';
  static const String mascotOnboarding09 =
      '${_baseIconLoginPath}onboarding-09.svg';
  static const String mascotOnboarding10 =
      '${_baseIconLoginPath}onboarding-10.svg';

  /// Onboarding mascots for tutorial steps 0–9 (1-based asset names).
  static const List<String> mascotOnboardingSteps = [
    mascotOnboarding01,
    mascotOnboarding02,
    mascotOnboarding03,
    mascotOnboarding04,
    mascotOnboarding05,
    mascotOnboarding06,
    mascotOnboarding07,
    mascotOnboarding08,
    mascotOnboarding09,
    mascotOnboarding10,
  ];

  static String mascotOnboardingForStep(int stepIndex) =>
      mascotOnboardingSteps[stepIndex.clamp(
        0,
        mascotOnboardingSteps.length - 1,
      )];

  // Placeholder image for fallback
  static String imgPlaceholder = '${_baseImagePath}placeholder.png';

  // Social-proof avatar photos used on the sign-up hero panel
  static const String person1 = '${_baseImagePath}person1.png';
  static const String person2 = '${_baseImagePath}person2.png';
  static const String person3 = '${_baseImagePath}person3.png';
  static const String person4 = '${_baseImagePath}person4.png';
  static const String person5 = '${_baseImagePath}person5.png';
  static const String google = '${_baseIconPath}google.svg';
  static const String apple = '${_baseIconPath}apple.svg';

  /// Ordered list for convenient iteration.
  static const List<String> avatarPhotos = [
    person1,
    person2,
    person3,
    person4,
    person5,
  ];

  // Weather widget icons
  static const String iconWeatherCloud = '${_baseIconWeatherPath}cloud.svg';
  static const String iconWeatherCloudFog =
      '${_baseIconWeatherPath}cloud_fog.svg';
  static const String iconWeatherCloudLightning =
      '${_baseIconWeatherPath}cloud_lightning.svg';
  static const String iconWeatherCloudRain =
      '${_baseIconWeatherPath}cloud_rain.svg';
  static const String iconWeatherSnowy = '${_baseIconWeatherPath}snowy.svg';
  static const String iconWeatherSunny = '${_baseIconWeatherPath}sunny.svg';
  static const String iconWeatherSunnyCloud =
      '${_baseIconWeatherPath}sunny_cloud.svg';
  static const String iconWeatherTemperatureDown =
      '${_baseIconWeatherPath}temperature_down.svg';
  static const String iconWeatherTemperatureUp =
      '${_baseIconWeatherPath}temperature_up.svg';

  // Dashboard icons
  static const String iconAddSheet = '${_baseIconDashboardPath}add_sheet.svg';
  static const String iconAddSmall = '${_baseIconDashboardPath}add_small.svg';
  static const String iconAddFolder = '${_baseIconDashboardPath}add_folder.svg';
  static const String iconScrollUp = '${_baseIconDashboardPath}scroll_up.svg';
  static const String iconDotsHorizontal =
      '${_baseIconDashboardPath}dots_horizontal.svg';
  static const String iconAddCustom = '${_baseIconDashboardPath}add_custom.svg';
  static const String iconLogout = '${_baseIconPath}log-out.svg';
  static const String iconFaceFrown = '${_baseIconPath}face-frown.svg';
  static const String iconReverseLeft = '${_baseIconPath}reverse-left.svg';
  static const String iconArrowLeft = '${_baseIconPath}arrow-left.svg';
  static const String iconRenameSheet =
      '${_baseIconDashboardPath}renameSheet.svg';
  static const String iconDeleteSheet =
      '${_baseIconDashboardPath}deleteSheet.svg';
  static const String iconPreview = '${_baseIconDashboardPath}preview.svg';
  static const String iconClose = '${_baseIconDashboardPath}close.svg';
  static const String settingsIconClose =
      '${_baseIconDashboardPath}x-close.svg';
  static const String iconChevronDown =
      '${_baseIconDashboardPath}chevron-down.svg';
  static const String iconChevronUp = '${_baseIconDashboardPath}chevron-up.svg';
  static const String iconLock = '${_baseIconDashboardPath}lock.svg';
  static const String iconCursor = '${_baseIconDashboardPath}cursor.svg';
  static const String iconLasso = '${_baseIconDashboardPath}lasso.svg';
  static const String iconBack = '${_baseIconDashboardPath}back.svg';
  static const String iconForward = '${_baseIconDashboardPath}forward.svg';
  static const String iconPencil = '${_baseIconDashboardPath}pencil.svg';
  static const String iconFigure = '${_baseIconDashboardPath}figure.svg';
  static const String iconSticker = '${_baseIconDashboardPath}sticker.svg';
  static const String iconText = '${_baseIconDashboardPath}text.svg';
  static const String iconNotesText = '${_baseIconNotesPath}text.svg';
  static const String iconNotesPaint = '${_baseIconNotesPath}paint.svg';
  static const String iconNotesLasso = '${_baseIconNotesPath}lasso.svg';
  static const String iconController =
      '${_baseIconDashboardPath}controller.svg';
  static const String iconFig1 = '${_baseIconDashboardPath}fig1.svg';
  static const String iconFig2 = '${_baseIconDashboardPath}fig2.svg';
  static const String iconFig3 = '${_baseIconDashboardPath}fig3.svg';
  static const String iconLeft = '${_baseIconDashboardPath}left.svg';
  static const String iconLeftWall = '${_baseIconDashboardPath}left_wall.svg';
  static const String iconRows = '${_baseIconDashboardPath}rows.svg';
  static const String iconMinus = '${_baseIconDashboardPath}minus.svg';
  static const String iconRight = '${_baseIconDashboardPath}right.svg';
  static const String iconPalette = '${_baseIconDashboardPath}palette.svg';
  static const String iconCheck = '${_baseIconPath}check.svg';
  static const String iconUploadReal = '${_baseIconDashboardPath}upload.svg';
  static const String activeSubscription =
      '${_baseIconPath}active_subscription.svg';
  static const String closeSubscription =
      '${_baseIconPath}close_subscription.svg';
  static const String iconCopy = '${_baseIconDashboardPath}copy.svg';
  static const String iconUpload = '${_baseIconPath}upload.svg';
  static const String iconEdit = '${_baseIconDashboardPath}pencil.svg';
  static const String iconGrab = '${_baseIconDashboardPath}grab.svg';
  static const String iconColorize = '${_baseIconDashboardPath}colorize.svg';
  static const String iconAlignmentLeft =
      '${_baseIconDashboardPath}alignmentLeft.svg';
  static const String iconAlignmentMiddle =
      '${_baseIconDashboardPath}alignmentMiddle.svg';
  static const String iconAlignmentRight =
      '${_baseIconDashboardPath}alignmentRight.svg';
  static const String iconAlignment = '${_baseIconDashboardPath}alignment.svg';

  static const String iconBold = '${_baseIconDashboardPath}bold.svg';
  static const String iconItalic = '${_baseIconDashboardPath}italic.svg';
  static const String iconUnderline = '${_baseIconDashboardPath}underline.svg';
  static const String iconStrikeThrough =
      '${_baseIconDashboardPath}strikeThrough.svg';
  static const String iconDashboardCheck = '${_baseIconDashboardPath}check.svg';
  static const String iconPlus = '${_baseIconPath}plus.svg';
  static const String iconDelete = '${_baseIconPath}trash-04.svg';
  static const String iconZap = '${_baseIconPath}zap.svg';
  static const String iconRefresh = '${_baseIconPath}refresh.svg';
  static const String iconRotate = '${_baseIconDashboardPath}rotate.svg';

  static const String iconChevronRight = '${_baseIconPath}chevron-right.svg';
  static const String barSearch = '${_baseIconPath}bar-search.svg';
  static const String iconCalendar = '${_baseIconPath}calendar.svg';
  static const String iconTasks = '${_baseIconPath}bar-check-circle.svg';
  static const String iconTrash = '${_baseIconPath}trash-04.svg';
  static const String ownerLogo = '${_baseImagePath}owner_logo.png';
  static const String paypal = '${_baseImagePath}paypal.png';
  static const String iconDownload = '${_baseIconPath}download.svg';

  static const String circle = '${_baseIconDashboardPath}circle.svg';
  static const String square = '${_baseIconDashboardPath}square.svg';
  static const String triangle = '${_baseIconDashboardPath}triangle.svg';
  static const String star = '${_baseIconDashboardPath}star.svg';
  static const String line = '${_baseIconDashboardPath}line.svg';
  static const String arrow = '${_baseIconDashboardPath}arrow.svg';
  static const String rectangle = '${_baseIconDashboardPath}rectangle.svg';
  static const String diamond = '${_baseIconDashboardPath}diamond.svg';
  static const String circleSharpest =
      '${_baseIconDashboardPath}circle-sharpest.svg';
  static const String polygon = '${_baseIconDashboardPath}polygon.svg';
  static const String circleSharp = '${_baseIconDashboardPath}circle-sharp.svg';

  // Dashboard images
  static const String imgSheetCardPreview =
      '${_baseImageDashboardPath}sheet_card_new_preview.png';
  static const String smileSticker = 'assets/a5_calendar_view_93.png';
  static const String imgStickerTransparent = '${stickersPath}transparent.png';
  static const String stickerExample = '${stickersPath}sticker-example.png';
}
