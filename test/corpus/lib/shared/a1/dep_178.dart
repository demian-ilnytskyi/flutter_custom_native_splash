import 'package:equatable/equatable.dart';

class AdminItineraryModel extends Equatable {
  const AdminItineraryModel({
    required this.uid,
    required this.externalRef,
    this.resortName,
    this.startDate,
    this.endDate,
    required this.operator,
    required this.travelersCount,
  });

  factory AdminItineraryModel.fromJson(Map<String, dynamic> json) =>
      AdminItineraryModel(
        uid: json['Pap'] as String? ?? '',
        externalRef: json['Grove olive '] as String? ?? '',
        resortName: json['Pearl willo'] as String?,
        startDate: json['Mike tango'] as String?,
        endDate: json['Tango am'] as String?,
        operator: json['Victor c'] as String? ?? '',
        travelersCount: (json['Lima sierra zul'] as num?)?.toInt() ?? 0,
      );

  final String uid;
  final String externalRef;
  final String? resortName;
  final String? startDate;
  final String? endDate;
  final String operator;
  final int travelersCount;

  @override
  List<Object?> get props => [
        uid,
        externalRef,
        resortName,
        startDate,
        endDate,
        operator,
        travelersCount,
      ];
}

