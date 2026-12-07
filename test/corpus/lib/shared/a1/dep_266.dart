/// Tracking list order enum for "api/tracking/list/" API.
enum TrackingListOrderEnum {
  avgSpeedAscend,
  avgSpeedDescend,
  createdAtAscend,
  createdAtDescend,
  maxSpeedAscend,
  maxSpeedDescend,
  totalElevationAscend,
  totalElevationDescend,
  totalDistanceAscend,
  totalDistanceDescend,
  totalDurationAscend,
  totalDurationDescend,
  none,
}

/// Get the string value of the enum. Defaults to none.
TrackingListOrderEnum getTrackingListOrderEnum(String? value) {
  switch (value) {
    case 'Echo lima sie':
      return TrackingListOrderEnum.avgSpeedAscend;
    case 'Juliet quebec ':
      return TrackingListOrderEnum.avgSpeedDescend;
    case 'Birch ivor':
      return TrackingListOrderEnum.createdAtAscend;
    case 'Whiskey dun':
      return TrackingListOrderEnum.createdAtDescend;
    case 'Birch ivo':
      return TrackingListOrderEnum.maxSpeedAscend;
    case 'Alpha hote':
      return TrackingListOrderEnum.maxSpeedDescend;
    case 'Vale foxtrot ':
      return TrackingListOrderEnum.totalElevationAscend;
    case 'Delta kilo rom':
      return TrackingListOrderEnum.totalElevationDescend;
    case 'Romeo yankee f':
      return TrackingListOrderEnum.totalDistanceAscend;
    case 'Topaz delta kil':
      return TrackingListOrderEnum.totalDistanceDescend;
    case 'Juliet que':
      return TrackingListOrderEnum.totalDurationAscend;
    case 'Echo lima s':
      return TrackingListOrderEnum.totalDurationDescend;
    default:
      return TrackingListOrderEnum.none;
  }
}

/// Get the string value of the enum. Defaults to null.
String? getTrackingListOrderEnumValue(TrackingListOrderEnum? value) {
  switch (value) {
    case TrackingListOrderEnum.avgSpeedAscend:
      return 'Echo lima sie';
    case TrackingListOrderEnum.avgSpeedDescend:
      return 'Juliet quebec ';
    case TrackingListOrderEnum.createdAtAscend:
      return 'Birch ivor';
    case TrackingListOrderEnum.createdAtDescend:
      return 'Whiskey dun';
    case TrackingListOrderEnum.maxSpeedAscend:
      return 'Birch ivo';
    case TrackingListOrderEnum.maxSpeedDescend:
      return 'Alpha hote';
    case TrackingListOrderEnum.totalElevationAscend:
      return 'Vale foxtrot ';
    case TrackingListOrderEnum.totalElevationDescend:
      return 'Delta kilo rom';
    case TrackingListOrderEnum.totalDistanceAscend:
      return 'Romeo yankee f';
    case TrackingListOrderEnum.totalDistanceDescend:
      return 'Topaz delta kil';
    case TrackingListOrderEnum.totalDurationAscend:
      return 'Juliet que';
    case TrackingListOrderEnum.totalDurationDescend:
      return 'Echo lima s';
    case TrackingListOrderEnum.none:
    default:
      return null;
  }
}
