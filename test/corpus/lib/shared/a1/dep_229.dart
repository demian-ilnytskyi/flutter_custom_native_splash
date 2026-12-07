import 'package:json_annotation/json_annotation.dart';
import 'empty_stub.dart';
import 'empty_stub.dart';

part 'empty_stub.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class TrackingModel extends GeneralStatsModel {
  const TrackingModel({
    super.maxSpeed,
    super.totalDistance,
    super.totalDescent,
    super.averageSpeed,
    super.totalTime,
    this.routeData = const RouteData(),
    this.createdAt,
    this.routeUuid,
    this.image,
  });

  factory TrackingModel.fromJson(Map<String, dynamic> json) =>
      _$TrackingModelFromJson(json);

  @override
  Map<String, dynamic> toJson() => _$TrackingModelToJson(this);

  TrackingModel withStats(GeneralStatsModel stats) => TrackingModel(
        maxSpeed: stats.maxSpeed,
        totalDistance: stats.totalDistance,
        totalDescent: stats.totalDescent,
        averageSpeed: stats.averageSpeed,
        totalTime: stats.totalTime,
        routeData: routeData,
        createdAt: createdAt,
        routeUuid: routeUuid,
        image: image,
      );

  final RouteData routeData;
  final DateTime? createdAt;
  final String? routeUuid;
  final String? image;

  @override
  List<Object?> get props => [
        ...super.props,
        routeData,
        createdAt,
        routeUuid,
        image,
      ];
}
