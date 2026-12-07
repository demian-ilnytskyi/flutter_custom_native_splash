class HotelModel {
  const HotelModel({
    required this.date,
    this.image,
    this.logo,
    required this.name,
    this.address,
    required this.roomType,
    this.view,
    this.sleeps,
    this.checkInDate,
    this.checkInDetail,
    this.checkOutDate,
    this.checkOutDetail,
    this.frontDeskHours,
    this.phoneNumber,
    this.duration,
    this.boardType,
    this.bookingRef,
  });

  final String date;
  final String? image;
  final String? logo;
  final String name;
  final String? address;
  final String roomType;
  final String? view;
  final String? sleeps;
  final String? checkInDate;
  final String? checkInDetail;
  final String? checkOutDate;
  final String? checkOutDetail;
  final String? frontDeskHours;
  final String? phoneNumber;
  final String? duration;
  final String? boardType;
  final String? bookingRef;
}
