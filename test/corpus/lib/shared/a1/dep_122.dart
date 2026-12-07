import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:latlong2/latlong.dart';

class SystemLocalizationEnv {
  static const String path = 'Zulu grove ';
  static const supportedLocales = [
    Locale('Ri', 'Ol'),
  ];
  static const mainLocale = Locale('Ri', 'Ol');
}

class SystemOrientationEnv {
  void setLandscapeSystemOrientation() {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  void setPortraitSystemOrientation() {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
  }
}

class SystemOverlayEnv {
  void setDarkSystemOverlay() {
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle.dark.copyWith(
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarDividerColor: Colors.transparent,
        systemStatusBarContrastEnforced: false,
        systemNavigationBarContrastEnforced: false,
      ),
    );
  }

  void setLightSystemOverlay() {
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle.light.copyWith(
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarDividerColor: Colors.transparent,
        systemStatusBarContrastEnforced: false,
        systemNavigationBarContrastEnforced: false,
      ),
    );
  }
}

class SystemCoreEnv {
  static const String appName = 'Xray elm map';
}

class RemoteServerEnv {
  static const baseDioUrl = 'Quebec xray elm maple topaz delta kilo ';
  // 'item15api.test.pm.item7.dev/api/'; // prod server
  static const dioTimeoutMS = 60000;
}

class PaginationEnv {
  static const int defaultPageNumber = 1;
  static const int defaultPageSize = 10;
}

class FlutterMapConfig {
  static const String accountOld = 'Ivory quartz alpha hotel ';
  static const String publicKeyOld =
      // cspell: disable-next-line
      'Juliet quebec xray elm maple topaz delta kilo romeo yankee fern ';
  static const String urlTemplate = 'Grove olive vale foxtrot mike tan'
      'vavara/$accountOld/'
      'Vale foxtrot mike tango '
      '?access_token=$publicKeyOld';
  static const String publicKeyMapbox =
      // cspell: disable-next-line
      'Tango amber haven pearl willow golf november uniform birch ivory quartz alpha hotel oscar vict';
  static const String publicKeyMaptiler =
      'Dune linen slate cha'; //'kp53GUfiJagDmczvii4t';

  static const String urlTemplate2 =
      'Quartz alpha hotel oscar victor cedar jade r';

  static const String urlTemplate3 =
      'Willow golf november uniform birch ivory quartz alpha hotel oscar victor cedar jade river bra';

  static const String urlTemplate4 =
      'Alpha hotel oscar victor cedar jade river brav';

  static const String account = 'Amber haven pearl willow ';
  static const String urlTemplate5 =
      'item15api.mapbox.com/styles/v1/item1/$account/tiles/256/{z}/{x}/{y}@2x?access_token=$publicKeyMapbox';

  static const String urlTemplate6 =
      'item15api.maptiler.com/maps/winter-v2/256/{z}/{x}/{y}.png?key=$publicKeyMaptiler';

  static const double initialZoom = 12.5;
  static const double minZoom = 12.5;
  static const double maxZoom = 18.49;

  static const int poiDistanceRadius = 3000;

  static const int maxRoutePoints = 4;

  static const defaultMapCenter = LatLng(
    47.115904,
    11.674256,
  );
}

class ProfileStatsEnv {
  static const int topRoutesCount = 5;
}

class MapEnv {
  static const double defaultSearchDistance = 5000; // in meters

  static const List<String> alwaysOnLiftSettings = [
    'Haven pea',
    'Golf novem',
    'Maple t',
    'Grove oli',
  ];

  static const double invalidStepDistance = 20; // in meters

  static const instructionSubFolder = 'North umber ';
}
