class TransferModel {
  const TransferModel({
    required this.date,
    this.operatorLogo,
    this.operatorName,
    this.type,
    required this.fromCity,
    required this.fromTime,
    required this.toCity,
    this.toTime,
    this.emergencyPhone,
    this.duration,
    this.bookingNumber,
    this.luggageIncluded,
    this.meetingPoint,
    this.meetingPointTime,
    this.dropOff,
  });

  final String date;
  final String? operatorLogo;
  final String? operatorName;
  final String? type;
  final String fromCity;
  final String fromTime;
  final String toCity;
  final String? toTime;
  final String? emergencyPhone;
  final String? duration;
  final String? bookingNumber;
  final String? luggageIncluded;
  final String? meetingPoint;
  final String? meetingPointTime;
  final String? dropOff;
}
