import 'package:json_annotation/json_annotation.dart';
import 'package:latlong2/latlong.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

part 'empty_stub.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class PointOfInterest extends LocationPoint {
  const PointOfInterest({
    this.title = '',
    this.description = '',
    this.category = '',
    this.address = '',
    this.type = PointOfInterestType.hillsAndRuns,
    required super.latitude,
    required super.longitude,
  });

  factory PointOfInterest.fromJson(Map<String, dynamic> json) =>
      _$PointOfInterestFromJson(json);

  final String title;
  final String description;
  final String category;
  final String address;
  final PointOfInterestType type;

  @JsonKey(includeFromJson: false, includeToJson: false)
  LatLng get latLng => LatLng(latitude.toDouble(), longitude.toDouble());

  @override
  Map<String, dynamic> toJson() => _$PointOfInterestToJson(this);

  @override
  String toString() =>
      'PointOfInterest{title: $title, type: $type, latitude: $latitude, longitude: $longitude}';
}
