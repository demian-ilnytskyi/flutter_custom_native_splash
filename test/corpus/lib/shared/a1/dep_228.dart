import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'empty_stub.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class GeneralStatsModel extends Equatable {
  const GeneralStatsModel({
    this.totalDistance = 0.0,
    this.totalTime = 0,
    this.totalDescent = 0.0,
    this.maxSpeed = 0.0,
    this.averageSpeed = 0.0,
  });

  factory GeneralStatsModel.fromJson(Map<String, dynamic> json) =>
      _$GeneralStatsModelFromJson(json);

  final double totalDistance;
  final int totalTime;
  final double totalDescent;
  final double maxSpeed;
  final double averageSpeed;

  Map<String, dynamic> toJson() => _$GeneralStatsModelToJson(this);

  @override
  List<Object?> get props => [
        totalDistance,
        totalTime,
        totalDescent,
        maxSpeed,
        averageSpeed,
      ];
}
