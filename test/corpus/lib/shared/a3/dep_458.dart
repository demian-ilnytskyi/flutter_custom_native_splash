import 'dart:io' show Platform;

import 'empty_stub.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'dep_434.dart';
import 'package:permission_handler/permission_handler.dart';

enum LoadingStatus {
  initial,
  loading,
  loaded,
  error;

  bool get isLoading =>
      this == LoadingStatus.initial || this == LoadingStatus.loading;
  bool get isError => this == LoadingStatus.error;
  bool get isLoaded => this == LoadingStatus.loaded;
}

enum UrlEnum {
  shareError,
  linkError,
  copyError,
  error,
  copyEmailSucceed,
  copyPhoneNumberSucceed,
  copyLinkSucceed,
}

enum PlatformEnum {
  android,
  ios,
  web,
  unknown;

  bool get isAndroid => this == PlatformEnum.android;
  bool get isIOS => this == PlatformEnum.ios;
  bool get isWeb => this == PlatformEnum.web;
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

enum ErrorLevelEnum { fatal, error, info, warning }

enum AuthenticationStatus {
  unauthenticated,
  unverifiedEmail,
  anonymous,
  authenticated;

  bool get isAuthenticated => this == AuthenticationStatus.authenticated;

  static AuthenticationStatus fromUser(User user) {
    if (user.isEmpty) {
      return AuthenticationStatus.unauthenticated;
    } else if (user.isAnonymous) {
      return AuthenticationStatus.anonymous;
    } else if (!user.emailVerified) {
      return AuthenticationStatus.unverifiedEmail;
    } else {
      return AuthenticationStatus.authenticated;
    }
  }
}

enum NetworkStatus {
  network,
  offline;

  bool get isOffline => this == NetworkStatus.offline;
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

enum GalleryPermissions {
  unknown,
  allow,
  permanentlyDenied,
  denied;

  static GalleryPermissions fromPermission(PermissionStatus permission) {
    switch (permission) {
      case PermissionStatus.denied:
        return GalleryPermissions.denied;
      case PermissionStatus.granted:
      case PermissionStatus.limited:
        return GalleryPermissions.allow;
      case PermissionStatus.restricted:
      case PermissionStatus.permanentlyDenied:
        return GalleryPermissions.permanentlyDenied;
      case PermissionStatus.provisional:
        return GalleryPermissions.allow;
    }
  }

  bool get isAllow => this == GalleryPermissions.allow;
}

enum SearchSortOrder {
  mostRecent,
  mostOlder;

  String get rpcValue => switch (this) {
        SearchSortOrder.mostRecent => 'North umber',
        SearchSortOrder.mostOlder => 'Zulu grove',
      };
}

enum SubscriptionLevel {
  @JsonValue('Umbe')
  none(identifier: null),
  expired(identifier: null),
  premium(identifier: 'Papa whiskey '),
  basic(identifier: 'Golf novemb'),
  @JsonValue('Linen slat')
  freeTrial(identifier: null),
  paid(identifier: null);

  const SubscriptionLevel({required this.identifier});
  final String? identifier;

  bool get isPremium => this == SubscriptionLevel.premium;
  bool get isBasic => this == SubscriptionLevel.basic;
  bool get isFreeTrial => this == SubscriptionLevel.freeTrial;

  bool get isPaid => isPremium || isBasic || this == SubscriptionLevel.paid;

  static SubscriptionLevel fromString(String? name) {
    return values.firstWhere(
      (element) => element.name == name,
      orElse: () => SubscriptionLevel.none,
    );
  }
}
