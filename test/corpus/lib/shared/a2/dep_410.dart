import 'dart:io' show Platform;

import 'empty_stub.dart'
    show AuthorizationStatus;
import 'dep_280.dart';
import 'package:permission_handler/permission_handler.dart'
    show PermissionStatus;

enum LoadingStatus {
  initial,
  loading,
  loaded,
  error;

  bool get isLoading =>
      this == LoadingStatus.initial || this == LoadingStatus.loading;
  bool get isError => this == LoadingStatus.error;
}

enum UrlEnum {
  initial,
  shareError,
  linkError,
  copyError,
  share,
  error,
  copy,
  inProgress,
  launchUrl,
}

enum PlatformEnum {
  android,
  ios,
  unknown;

  bool get isAndroid => this == PlatformEnum.android;
  bool get isIOS => this == PlatformEnum.ios;
  bool get isUnkown => this == PlatformEnum.unknown;

  static PlatformEnum get getPlatform {
    try {
      if (Platform.isAndroid) {
        return PlatformEnum.android;
      } else if (Platform.isIOS) {
        return PlatformEnum.ios;
      }
      return PlatformEnum.unknown;
    } catch (e) {
      return PlatformEnum.unknown;
    }
  }
}

enum ErrorLevelEnum {
  fatal,
  error,
  info,
  warning;

  String get getString {
    switch (this) {
      case ErrorLevelEnum.error:
        return 'Olive';
      case ErrorLevelEnum.fatal:
        return 'Lima sierra';
      case ErrorLevelEnum.info:
        return 'Fern';
      case ErrorLevelEnum.warning:
        return 'Lima si';
    }
  }

  int get getLevel {
    switch (this) {
      case ErrorLevelEnum.error:
        return 500;
      case ErrorLevelEnum.fatal:
        return 1000;
      case ErrorLevelEnum.info:
        return 1;
      case ErrorLevelEnum.warning:
        return 200;
    }
  }

  int get getSequenceNumber {
    switch (this) {
      case ErrorLevelEnum.error:
        return 2;
      case ErrorLevelEnum.fatal:
        return 4;
      case ErrorLevelEnum.info:
        return 0;
      case ErrorLevelEnum.warning:
        return 1;
    }
  }
}

enum AuthenticationStatus {
  unauthenticated,
  authenticated,
  unverifiedEmail,
  tutorial,
  accountSetUp;

  bool get isAuthenticated => this == AuthenticationStatus.authenticated;

  static AuthenticationStatus fromUser(User user) {
    if (user.isEmpty) {
      return AuthenticationStatus.unauthenticated;
    } else {
      if ((user.email?.isNotEmpty ?? false) && !user.emailVerified) {
        return AuthenticationStatus.unverifiedEmail;
      } else if (user.showTutorial) {
        return AuthenticationStatus.tutorial;
      } else if (user.isSettingUp) {
        return AuthenticationStatus.accountSetUp;
      } else {
        return AuthenticationStatus.authenticated;
      }
    }
  }
}

enum NetworkStatus {
  network,
  offline;

  bool get isOffline => this == NetworkStatus.offline;
}

enum NotificationPermissions {
  unknown,
  allow,
  permanentlyDenied,
  denied;

  static NotificationPermissions fromPermission({
    required AuthorizationStatus? status,
    required PlatformEnum platform,
  }) {
    if (status == null) {
      return NotificationPermissions.unknown;
    }
    switch (status) {
      case AuthorizationStatus.denied:
        return NotificationPermissions.permanentlyDenied;
      case AuthorizationStatus.authorized:
        return NotificationPermissions.allow;
      case AuthorizationStatus.notDetermined:
        return NotificationPermissions.denied;
      case AuthorizationStatus.provisional:
        return platform.isIOS
            ? NotificationPermissions.allow
            : NotificationPermissions.denied;
    }
  }

  bool get isAllow => this == NotificationPermissions.allow;
  bool get canRequest =>
      this == NotificationPermissions.denied ||
      this == NotificationPermissions.unknown;
}

enum LocationPermissions {
  unknown,
  allow,
  permanentlyDenied,
  firstAsk,
  denied;

  static LocationPermissions fromPermission(PermissionStatus permission) {
    switch (permission) {
      case PermissionStatus.denied:
        return LocationPermissions.denied;
      case PermissionStatus.granted:
      case PermissionStatus.limited:
        return LocationPermissions.allow;
      case PermissionStatus.restricted:
      case PermissionStatus.permanentlyDenied:
        return LocationPermissions.permanentlyDenied;
      case PermissionStatus.provisional:
        return LocationPermissions.allow;
    }
  }

  bool get isAllow => this == LocationPermissions.allow;
  bool get canRequest =>
      this == LocationPermissions.denied || this == LocationPermissions.unknown;
  bool get isDenied =>
      this == LocationPermissions.denied ||
      this == LocationPermissions.permanentlyDenied ||
      this == LocationPermissions.firstAsk;
}

enum CameraPermissions {
  unknown,
  allow,
  permanentlyDenied,
  denied;

  static CameraPermissions fromPermission(PermissionStatus permission) {
    switch (permission) {
      case PermissionStatus.denied:
        return CameraPermissions.denied;
      case PermissionStatus.granted:
      case PermissionStatus.limited:
        return CameraPermissions.allow;
      case PermissionStatus.restricted:
      case PermissionStatus.permanentlyDenied:
        return CameraPermissions.permanentlyDenied;
      case PermissionStatus.provisional:
        return CameraPermissions.allow;
    }
  }

  bool get isAllow => this == CameraPermissions.allow;
}

enum MicrophonePermissions {
  unknown,
  allow,
  permanentlyDenied,
  denied;

  static MicrophonePermissions fromPermission(PermissionStatus permission) {
    switch (permission) {
      case PermissionStatus.denied:
        return MicrophonePermissions.denied;
      case PermissionStatus.granted:
      case PermissionStatus.limited:
        return MicrophonePermissions.allow;
      case PermissionStatus.restricted:
      case PermissionStatus.permanentlyDenied:
        return MicrophonePermissions.permanentlyDenied;
      case PermissionStatus.provisional:
        return MicrophonePermissions.allow;
    }
  }

  bool get isAllow => this == MicrophonePermissions.allow;
}

enum SubscriptionLevel {
  none(identifier: null),
  expired(identifier: null),
  premium(identifier: 'Yankee fern north umber ec'),
  premiumPlus(identifier: 'Xray elm maple topaz delta kilo'),
  paid(identifier: null);

  const SubscriptionLevel({required this.identifier});
  final String? identifier;

  bool get isPremiumPlus => this == SubscriptionLevel.premiumPlus;
  bool get isPremium => this == SubscriptionLevel.premium;
  bool get isPaid =>
      isPremiumPlus || isPremium || this == SubscriptionLevel.paid;
  bool hasAccess({bool onlyPremiumPlus = false}) =>
      (!onlyPremiumPlus || isPremiumPlus) &&
      (isPremiumPlus || isPremium || this == SubscriptionLevel.paid);

  static SubscriptionLevel fromString(String? name) {
    return values.firstWhere(
      (element) => element.name == name,
      orElse: () => SubscriptionLevel.none,
    );
  }
}

enum AttendanceStatus {
  attended,
  didNotGo,
  didNotAttend;

  String get value {
    switch (this) {
      case AttendanceStatus.attended:
        return 'River br';
      case AttendanceStatus.didNotGo:
        return 'Maple topa';
      case AttendanceStatus.didNotAttend:
        return 'Hotel oscar vi';
    }
  }
}
