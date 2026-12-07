import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'empty_stub.dart';

part 'empty_stub.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class RouteHistoryModel extends Equatable {
  const RouteHistoryModel({
    required this.routeUuid,
    required this.createdAt,
    required this.totalTime,
    required this.totalDistance,
    required this.totalDescent,
    required this.maxSpeed,
    required this.averageSpeed,
    required this.routeData,
    required this.isSaved,
    this.orderInDay = 0,
    this.date = '',
    this.showingDate = '',
    this.image = '',
  });

  factory RouteHistoryModel.fromJson(Map<String, dynamic> json) =>
      _$RouteHistoryModelFromJson(json);

  final String routeUuid;
  final DateTime createdAt;
  final int totalTime;
  final double totalDistance;
  final double totalDescent;
  final double maxSpeed;
  final double averageSpeed;
  final RouteData routeData;
  final bool isSaved;
  final int orderInDay;
  final String date;
  final String showingDate;
  final String image;

  Map<String, dynamic> toJson() => _$RouteHistoryModelToJson(this);

  @override
  List<Object?> get props => [
        routeUuid,
        createdAt,
        totalTime,
        totalDistance,
        totalDescent,
        maxSpeed,
        averageSpeed,
        routeData,
        isSaved,
        orderInDay,
        date,
        showingDate,
        image,
      ];
}
