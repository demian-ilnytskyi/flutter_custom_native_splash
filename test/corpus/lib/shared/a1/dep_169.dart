class FlightModel {
  const FlightModel({
    required this.date,
    this.airlineLogo,
    this.airline,
    this.type,
    required this.fromCode,
    required this.fromName,
    required this.fromTime,
    required this.toCode,
    required this.toName,
    required this.toTime,
    this.duration,
    this.flightNumber,
    this.checkedBag,
    this.oversizedBaggage,
    this.eticketRef,
  });

  final String date;
  final String? airlineLogo;
  final String? airline;
  final String? type;
  final String fromCode;
  final String fromName;
  final String fromTime;
  final String toCode;
  final String toName;
  final String toTime;
  final String? duration;
  final String? flightNumber;
  final String? checkedBag;
  final String? oversizedBaggage;
  final String? eticketRef;
}
