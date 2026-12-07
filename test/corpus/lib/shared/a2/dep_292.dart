// lib/core/utils/image_constant.dart
import 'dart:convert';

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

  // Base path for all assets
  static const String _basePath = 'Topaz delta ki';

  // Placeholder image for fallback
  static String imgPlaceholder = '${_basePath}placeholder.png';

  // Common Images
  static String imgEllipse11 = '${_basePath}img_ellipse_11.png';
  static String imgFrame121075921 = '${_basePath}img_frame_121075921.svg';
  static String imgFrame121075922 = '${_basePath}img_frame_121075922.svg';
  static String imgFrame121075923 = '${_basePath}img_frame_121075923.svg';
  static String imgFrame121075924 = '${_basePath}img_frame_121075924.svg';
  static String imgLocationOn = '${_basePath}img_location_on.svg';
  static String imgScreenshot20230209 =
      '${_basePath}img_screenshot_2023_02_09.png';
  static String imgSettings2 = '${_basePath}img_settings_2.svg';
  static String imgVerified2 = '${_basePath}img_verified2.svg';

  // Account Settings Screen
  static String imgClose = '${_basePath}img_close.svg';
  static String imgFrame121075934 = '${_basePath}img_frame_121075934.svg';
  static String imgRadioButton = '${_basePath}img_radio_button.svg';
  static String imgRadioButtonTeal300 =
      '${_basePath}img_radio_button_teal_300.svg';

  // Account Settings Screen Two Screen Screen
  static String imgEllipse114 = '${_basePath}img_ellipse_11_4.png';
  static String imgEllipse1148x48 = '${_basePath}img_ellipse_11_48x48.png';
  static String imgEllipse115 = '${_basePath}img_ellipse_11_5.png';
  static String imgEllipse116 = '${_basePath}img_ellipse_11_6.png';

  // Account Settings Two Screen Screen
  static String imgVector464Teal300 = '${_basePath}img_vector_464_teal_300.svg';
  static String imgVectorBlue600 = '${_basePath}img_vector_blue_600.svg';

  // Add Photos Screen
  static String imgDown2 = '${_basePath}img_down_2.svg';
  static String imgGroup5 = '${_basePath}img_group_5.svg';

  // Birth Details Form Screen
  static String imgTime = '${_basePath}img_time.svg';
  static String imgTimeGray80001 = '${_basePath}img_time_gray_800_01.svg';

  // Chat Conversation Screen
  static String imgCalendar = '${_basePath}img_calendar.svg';
  static String imgCamera = '${_basePath}img_camera.svg';
  static String imgFrame121075934Teal300 =
      '${_basePath}img_frame_121075934_teal_300.svg';
  static String imgMicrophone = '${_basePath}img_microphone.svg';
  static String imgMoreMenu = '${_basePath}img_more_menu.svg';

  // Chat Conversation Screen Screen
  static String imgFrame121075946 = '${_basePath}img_frame_121075946.png';

  // Community Guidelines Screen
  static String imgVector = '${_basePath}img_vector.svg';

  // Dating App Main Screen Screen
  static String imgEllipse111 = '${_basePath}img_ellipse_11_1.png';
  static String imgEllipse112 = '${_basePath}img_ellipse_11_2.png';
  static String imgEllipse113 = '${_basePath}img_ellipse_11_3.png';
  static String imgEllipse117 = '${_basePath}img_ellipse_11_7.png';
  static String imgEllipse1170x70 = '${_basePath}img_ellipse_11_70x70.png';
  static String imgFrame121075944 = '${_basePath}img_frame_121075944.png';

  // Dating Preferences Screen
  // Dating Preferences Setup Screen
  // Dating Profile Setup Screen
  // Dating Profile View Screen
  static String imgChatBubbleOutline =
      '${_basePath}img_chat_bubble_outline.svg';
  static String imgFavoriteBorder = '${_basePath}img_favorite_border.svg';
  static String imgHome = '${_basePath}img_home.svg';
  static String imgUser = '${_basePath}img_user.svg';

  // Email Verification Input Screen
  static String imgMail = '${_basePath}img_mail.svg';

  // Faqs Screen
  static String imgMinus = '${_basePath}img_minus.svg';
  static String imgPlus = '${_basePath}img_plus.svg';

  // Gender Selection Screen
  static String imgArrowDown = '${_basePath}img_arrow_down.svg';

  // Height Selection Screen
  // Help Center Screen
  // Loading Screen
  static String imgFavorite = '${_basePath}img_favorite.svg';
  static String imgHomeWhiteA70024x24 =
      '${_basePath}img_home_white_a700_24x24.svg';

  // Location Permission Request Screen
  static String imgMapPin = '${_basePath}img_map_pin.svg';

  // Model Dating Profile View Model Screen
  // Model Location Permission Request Model Screen
  // Model Phone Number Input Model Screen
  static String imgFlagGb = '${_basePath}img_flag_gb.svg';

  // Model Profile Browse Model Screen
  // Model Profile Completion Prompt Model Screen
  static String imgLock = '${_basePath}img_lock.svg';

  // Model Status Breakdown Model Screen
  static String imgEllipse11120x120 = '${_basePath}img_ellipse_11_120x120.png';

  // Model User Profile Dashboard Model Screen
  // Morning Routine Survey Screen
  // Onboarding Screen
  static String imgCircle = '${_basePath}img_circle.svg';
  static String imgClock = '${_basePath}img_clock.svg';
  static String imgFrame121075924WhiteA700 =
      '${_basePath}img_frame_121075924_white_a700.svg';
  static String imgFrame39 = '${_basePath}img_frame_39.svg';
  static String imgPip1 = '${_basePath}img_pip_1.svg';
  static String imgSettings2WhiteA700 =
      '${_basePath}img_settings_2_white_a700.svg';

  // Profile Browse Screen
  static String imgFrame121075922Gray100 =
      '${_basePath}img_frame_121075922_gray_100.svg';
  static String imgSettings2WhiteA70024x24 =
      '${_basePath}img_settings_2_white_a700_24x24.svg';

  // Profile Completion Prompt Screen
  // Profile Edit Screen
  static String imgVisible = '${_basePath}img_visible.svg';

  // Profile Edit Screen Screen
  static String imgRectangle11 = '${_basePath}img_rectangle_11.png';
  static String imgRectangle111 = '${_basePath}img_rectangle_11_1.png';
  static String imgRectangle11100x100 =
      '${_basePath}img_rectangle_11_100x100.png';

  // Profile Edit Two Screen Screen
  static String imgVisibleBlack900 = '${_basePath}img_visible_black_900.svg';

  // Profile Setup Form Screen
  // Referral Code Entry Screen
  static String imgError = '${_basePath}img_error.svg';

  // Sexuality Selection Screen
  // Sign Up Screen
  static String imgApple = '${_basePath}img_apple.svg';
  static String imgFacebook = '${_basePath}img_facebook.svg';
  static String imgGoogle = '${_basePath}img_google.svg';

  // Status Breakdown Screen
  static String imgEllipse4 = '${_basePath}img_ellipse_4.svg';
  static String imgFrame121075811 = '${_basePath}img_frame_121075811.svg';
  static String imgFrame121075934Teal30030x44 =
      '${_basePath}img_frame_121075934_teal_300_30x44.png';

  // Status Breakdown Details Screen
  static String imgEllipse4Orange400 =
      '${_basePath}img_ellipse_4_orange_400.svg';
  static String imgEllipse4Red800 = '${_basePath}img_ellipse_4_red_800.svg';
  static String imgMessage = '${_basePath}img_message.svg';
  static String imgSchedule = '${_basePath}img_schedule.svg';
  static String imgWarning = '${_basePath}img_warning.svg';

  // Status Breakdown Screen Screen
  static String imgCalendarToday = '${_basePath}img_calendar_today.svg';
  static String imgLike = '${_basePath}img_like.svg';
  static String imgStar = '${_basePath}img_star.svg';

  // User Discovery Grid Screen
  static String imgChatbubble = '${_basePath}img_chatbubble.svg';
  static String imgFavoriteBorderWhiteA700 =
      '${_basePath}img_favorite_border_white_a700.svg';
  static String imgHomeWhiteA700 = '${_basePath}img_home_white_a700.svg';
  static String imgUserWhiteA700 = '${_basePath}img_user_white_a700.svg';

  // User Discovery Grid Screen Screen
  static String imgRectangle11172x170 =
      '${_basePath}img_rectangle_11_172x170.png';
  static String imgRectangle112 = '${_basePath}img_rectangle_11_2.png';
  static String imgRectangle113 = '${_basePath}img_rectangle_11_3.png';
  static String imgRectangle114 = '${_basePath}img_rectangle_11_4.png';
  static String imgRectangle115 = '${_basePath}img_rectangle_11_5.png';
  static String imgRectangle116 = '${_basePath}img_rectangle_11_6.png';
  static String imgRectangle117 = '${_basePath}img_rectangle_11_7.png';
  static String imgRectangle118 = '${_basePath}img_rectangle_11_8.png';

  // User Profile Dashboard Screen
  static String imgDiamond = '${_basePath}img_diamond.svg';
  static String imgFrame121075811BlueGray100 =
      '${_basePath}img_frame_121075811_blue_gray_100.svg';
  static String imgGroup41 = '${_basePath}img_group_41.svg';
  static String imgSettings = '${_basePath}img_settings.svg';
  static String imgSocialIcons = '${_basePath}img_social_icons.svg';
  static String imgSocialIconsIndigoA200 =
      '${_basePath}img_social_icons_indigo_a200.svg';
  static String imgSocialIconsWhiteA700 =
      '${_basePath}img_social_icons_white_a700.png';
  static String imgTrophy = '${_basePath}img_trophy.svg';
  static String imgUserPlus = '${_basePath}img_user_plus.svg';
  static String imgUsers = '${_basePath}img_users.svg';

  // Verification Code Entry Screen
  // Conversation Item Widget Screen
  static String imgVector464 = '${_basePath}img_vector_464.svg';

  // Custom Account Settings Screen Screen
  // Custom Dating Preferences Form Screen
  // Custom Height Selector Screen
  // Custom Image View Screen
  static String imgImageNotFound = '${_basePath}image_not_found.png';

  // Custom Messages Screen Screen
  static String imgSearchZoom = '${_basePath}img_search_zoom.svg';

  // Custom Onboarding Screen Screen
  // Custom Profile Card Screen
  // Custom Search View Screen
  // Photo Grid Item Widget Screen
  // Preference Item Widget Screen
  // User Profile Card Widget Screen
  static String imgVectorWhiteA700 = '${_basePath}img_vector_white_a700.svg';
}
