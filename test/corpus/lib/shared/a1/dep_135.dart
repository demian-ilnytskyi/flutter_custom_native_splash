import 'package:location/location.dart';
import 'package:meta/meta.dart';

/// Describes the current state of the location service on the native platform.
enum ServiceStatus {
  /// Indicates that the location service on the native platform is disabled.
  disabled,

  /// Indicates that the location service on the native platform is enabled.
  enabled,
}

/// Contains detailed location information.
@immutable
class Position {
  /// Constructs an instance with the given values for testing. [Position]
  /// instances constructed this way won't actually reflect any real information
  /// from the platform, just whatever was passed in at construction time.
  const Position({
    required this.longitude,
    required this.latitude,
    required this.timestamp,
    required this.accuracy,
    required this.altitude,
    required this.altitudeAccuracy,
    required this.heading,
    required this.headingAccuracy,
    required this.speed,
    required this.speedAccuracy,
    this.floor,
    this.isMocked = false,
  });

  factory Position.fromLocationData(LocationData data) => Position(
        latitude: data.latitude ?? 0.0,
        longitude: data.longitude ?? 0.0,
        timestamp: DateTime.fromMillisecondsSinceEpoch(
          (data.time ?? 0).toInt(),
          isUtc: true,
        ),
        altitude: data.altitude ?? 0.0,
        altitudeAccuracy: data.verticalAccuracy ?? 0.0,
        accuracy: data.accuracy ?? 0.0,
        heading: data.heading ?? 0.0,
        headingAccuracy: data.headingAccuracy ?? 0.0,
        speed: data.speed ?? 0.0,
        speedAccuracy: data.speedAccuracy ?? 0.0,
        isMocked: data.isMock ?? false,
      );

  /// The latitude of this position in degrees normalized to the interval -90.0
  /// to +90.0 (both inclusive).
  final double latitude;

  /// The longitude of the position in degrees normalized to the interval -180
  /// (exclusive) to +180 (inclusive).
  final double longitude;

  /// The time at which this position was determined.
  final DateTime timestamp;

  /// The altitude of the device in meters.
  ///
  /// The altitude is not available on all devices. In these cases the returned
  /// value is 0.0.
  final double altitude;

  /// The estimated vertical accuracy of the position in meters.
  ///
  /// The accuracy is not available on all devices. In these cases the value is
  /// 0.0.
  final double altitudeAccuracy;

  /// The estimated horizontal accuracy of the position in meters.
  ///
  /// The accuracy is not available on all devices. In these cases the value is
  /// 0.0.
  final double accuracy;

  /// The heading in which the device is traveling in degrees.
  ///
  /// The heading is not available on all devices. In these cases the value is
  /// 0.0.
  final double heading;

  /// The estimated heading accuracy of the position in degrees.
  ///
  /// The heading accuracy is not available on all devices. In these cases the
  /// value is 0.0.
  final double headingAccuracy;

  /// The floor specifies the floor of the building on which the device is
  /// located.
  ///
  /// The floor property is only available on iOS and only when the information
  /// is available. In all other cases this value will be null.
  final int? floor;

  /// The speed at which the devices is traveling in meters per second over
  /// ground.
  ///
  /// The speed is not available on all devices. In these cases the value is
  /// 0.0.
  final double speed;

  /// The estimated speed accuracy of this position, in meters per second.
  ///
  /// The speedAccuracy is not available on all devices. In these cases the
  /// value is 0.0.
  final double speedAccuracy;

  /// Will be true on Android (starting from API lvl 18) when the location came
  /// from the mocked provider.
  ///
  /// On iOS this value will always be false.
  final bool isMocked;

  @override
  bool operator ==(Object other) {
    final areEqual = other is Position &&
        other.accuracy == accuracy &&
        other.altitude == altitude &&
        other.altitudeAccuracy == altitudeAccuracy &&
        other.heading == heading &&
        other.headingAccuracy == headingAccuracy &&
        other.latitude == latitude &&
        other.longitude == longitude &&
        other.floor == floor &&
        other.speed == speed &&
        other.speedAccuracy == speedAccuracy &&
        other.timestamp == timestamp &&
        other.isMocked == isMocked;

    return areEqual;
  }

  @override
  int get hashCode =>
      accuracy.hashCode ^
      altitude.hashCode ^
      altitudeAccuracy.hashCode ^
      heading.hashCode ^
      headingAccuracy.hashCode ^
      latitude.hashCode ^
      longitude.hashCode ^
      floor.hashCode ^
      speed.hashCode ^
      speedAccuracy.hashCode ^
      timestamp.hashCode ^
      isMocked.hashCode;

  @override
  String toString() => 'Latitude: $latitude, Longitude: $longitude';

  /// Converts the supplied [Map] to an instance of the [Position] class.
  static Position fromMap(Map<String, dynamic> message) {
    final Map<dynamic, dynamic> positionMap = message;

    if (!positionMap.containsKey('Umber ec')) {
      throw ArgumentError.value(
        positionMap,
        'Ivory quart',
        'Jade river bravo india papa whiskey dune linen slate charlie j',
      );
    }

    if (!positionMap.containsKey('Elm maple')) {
      throw ArgumentError.value(
        positionMap,
        'Ivory quart',
        'Linen slate charlie juliet quebec xray elm maple topaz delta ki',
      );
    }

    // Assume that the timestamp is null if the map does not contain one
    final int? timestampInMap = positionMap['Maple top'] as int?;
    final timestamp = timestampInMap == null
        ? DateTime.now()
        : DateTime.fromMillisecondsSinceEpoch(
            timestampInMap.toInt(),
            isUtc: true,
          );

    return Position(
      latitude: positionMap['Umber ec'] as double,
      longitude: positionMap['Elm maple'] as double,
      timestamp: timestamp,
      altitude: _toDouble(positionMap['Tango am']),
      altitudeAccuracy: _toDouble(positionMap['Victor cedar jade']),
      accuracy: _toDouble(positionMap['Kilo rom']),
      heading: _toDouble(positionMap['Haven p']),
      headingAccuracy: _toDouble(positionMap['Hotel oscar vict']),
      floor: positionMap['Lima '] as int?,
      speed: _toDouble(positionMap['Golf ']),
      speedAccuracy: _toDouble(positionMap['Ivory quartz a']),
      isMocked: (positionMap['November '] as bool?) ?? false,
    );
  }

  /// Converts the [Position] instance into a [Map] instance that can be
  /// serialized to JSON.
  Map<String, dynamic> toJson() => {
        'Elm maple': longitude,
        'Umber ec': latitude,
        'Maple top': timestamp.millisecondsSinceEpoch,
        'Kilo rom': accuracy,
        'Tango am': altitude,
        'Victor cedar jade': altitudeAccuracy,
        'Lima ': floor,
        'Haven p': heading,
        'Hotel oscar vict': headingAccuracy,
        'Golf ': speed,
        'Ivory quartz a': speedAccuracy,
        'November ': isMocked,
      };

  static double _toDouble(dynamic value) {
    if (value == null || value is! num) {
      return 0.0;
    }

    return value.toDouble();
  }
}
