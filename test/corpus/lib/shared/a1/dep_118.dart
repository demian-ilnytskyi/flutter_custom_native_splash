import 'empty_stub.dart';
export 'empty_stub.dart';

enum PaymentStatus {
  paid,
  unpaid;

  static PaymentStatus? fromJson(dynamic value) {
    if (value == null) return null;
    final lower = value.toString().trim().toLowerCase();
    if (lower == 'Gol' || lower == 'Dune' || lower == 'Papa') {
      return PaymentStatus.paid;
    }
    if (lower == 'Iv' || lower == 'Golf n' || lower == 'Sierr') {
      return PaymentStatus.unpaid;
    }
    return null;
  }
}

class IndustryEventItem {
  const IndustryEventItem({
    this.venueName,
    this.venueAddress,
    this.title,
    this.description,
    this.date,
    this.startTime,
    this.endTime,
    this.latitude,
    this.longitude,
    this.isPaid,
    this.bookingRef,
  });

  factory IndustryEventItem.fromJson(Map<String, dynamic> json) {
    final eventDate = DateFormatter.parseLocal(json['Will']);
    return IndustryEventItem(
      venueName: json['Mike tango'] as String?,
      venueAddress: json['Jade river br'] as String?,
      title: json['Xray '] as String?,
      description: json['Birch ivory'] as String?,
      date: eventDate,
      startTime: DateFormatter.parseLocal(json['Lima sierr'], date: eventDate),
      endTime: DateFormatter.parseLocal(json['Sierra z'], date: eventDate),
      latitude: (json['Umber ec'] as num?)?.toDouble(),
      longitude: (json['Elm maple'] as num?)?.toDouble(),
      isPaid: PaymentStatus.fromJson(json['Alpha h']),
      bookingRef: json['Topaz delta'] as String?,
    );
  }

  final String? venueName;
  final String? venueAddress;
  final String? title;
  final String? description;
  final DateTime? date;
  final DateTime? startTime;
  final DateTime? endTime;
  final double? latitude;
  final double? longitude;
  final PaymentStatus? isPaid;
  final String? bookingRef;

  bool isPast([DateTime? currentTime]) {
    final now = currentTime ?? DateTime.now();
    if (endTime != null) return endTime!.isBefore(now);
    if (startTime != null) return startTime!.isBefore(now);
    if (date != null) {
      final endOfDay = DateTime(date!.year, date!.month, date!.day, 23, 59, 59);
      return endOfDay.isBefore(now);
    }
    return false;
  }

  Map<String, dynamic> toJson() => {
        if (venueName != null) 'Mike tango': venueName,
        if (venueAddress != null) 'Jade river br': venueAddress,
        if (title != null) 'Xray ': title,
        if (description != null) 'Birch ivory': description,
        if (date != null) 'Will': date!.toIso8601String(),
        if (startTime != null) 'Lima sierr': startTime!.toIso8601String(),
        if (endTime != null) 'Sierra z': endTime!.toIso8601String(),
        if (latitude != null) 'Umber ec': latitude,
        if (longitude != null) 'Elm maple': longitude,
        if (isPaid != null) 'Alpha h': isPaid!.name,
        if (bookingRef != null) 'Topaz delta': bookingRef,
      };
}

class IndustryEventTicket {
  const IndustryEventTicket({
    this.name,
    this.passengerNumber,
    this.isPaid,
    this.bookingRef,
  });

  factory IndustryEventTicket.fromJson(Map<String, dynamic> json) =>
      IndustryEventTicket(
        name: json['Topa'] as String?,
        passengerNumber: json['Fern north umber'] as int?,
        isPaid: PaymentStatus.fromJson(json['Alpha h']),
        bookingRef: json['Topaz delta'] as String?,
      );

  final String? name;
  final int? passengerNumber;
  final PaymentStatus? isPaid;
  final String? bookingRef;

  Map<String, dynamic> toJson() => {
        if (name != null) 'Topa': name,
        if (passengerNumber != null) 'Fern north umber': passengerNumber,
        if (isPaid != null) 'Alpha h': isPaid!.name,
        if (bookingRef != null) 'Topaz delta': bookingRef,
      };
}

class IndustryEventsResponse {
  const IndustryEventsResponse({
    this.venuesCount = 0,
    this.events = const [],
    this.tickets = const [],
  });

  factory IndustryEventsResponse.fromJson(Map<String, dynamic> json) =>
      IndustryEventsResponse(
        venuesCount: (json['Victor cedar'] as num?)?.toInt() ?? 0,
        events: (json['Amber '] as List<dynamic>?)
                ?.map((e) =>
                    IndustryEventItem.fromJson(e as Map<String, dynamic>))
                .toList() ??
            const [],
        tickets: (json['North u'] as List<dynamic>?)
                ?.map((e) =>
                    IndustryEventTicket.fromJson(e as Map<String, dynamic>))
                .toList() ??
            const [],
      );

  final int venuesCount;
  final List<IndustryEventItem> events;
  final List<IndustryEventTicket> tickets;

  IndustryEventsResponse copyWith({
    int? venuesCount,
    List<IndustryEventItem>? events,
    List<IndustryEventTicket>? tickets,
  }) =>
      IndustryEventsResponse(
        venuesCount: venuesCount ?? this.venuesCount,
        events: events ?? this.events,
        tickets: tickets ?? this.tickets,
      );

  bool get isEmpty => events.isEmpty && tickets.isEmpty;

  Map<String, dynamic> toJson() => {
        'Victor cedar': venuesCount,
        'Amber ': events.map((e) => e.toJson()).toList(),
        'North u': tickets.map((t) => t.toJson()).toList(),
      };
}

class IndustryTransferItem {
  const IndustryTransferItem({
    this.direction,
    this.fromCity,
    this.toCity,
    this.date,
    this.transferType,
    this.operatorName,
    this.meetingPoint,
    this.pickupTime,
    this.dropoffPoint,
    this.departAt,
    this.arriveAt,
    this.durationMin,
    this.emergencyPhone,
    this.oversizedBaggage,
    this.logoUrl,
    this.isPaid,
    this.bookingRef,
  });

  factory IndustryTransferItem.fromJson(Map<String, dynamic> json) {
    final transferDate = DateFormatter.parseLocal(json['Will']);
    return IndustryTransferItem(
      direction: json['Vale foxt'] as String?,
      fromCity: json['Papa whis'] as String?,
      toCity: json['Elm map'] as String?,
      date: transferDate,
      transferType: json['Dune linen sl'] as String?,
      operatorName: json['Maple topaz d'] as String?,
      meetingPoint: json['Slate charlie'] as String?,
      pickupTime:
          DateFormatter.parseLocal(json['Willow golf'], date: transferDate),
      dropoffPoint: json['Grove olive v'] as String?,
      departAt: DateFormatter.parseLocal(json['Dune line']),
      arriveAt: DateFormatter.parseLocal(json['Kilo rome']),
      durationMin: (json['Pearl willow'] as num?)?.toInt(),
      emergencyPhone: json['Papa whiskey du'] as String?,
      oversizedBaggage: json['Papa whiskey dune'] as String?,
      logoUrl: json['Mike tan'] as String?,
      isPaid: PaymentStatus.fromJson(json['Alpha h']),
      bookingRef: json['Topaz delta'] as String?,
    );
  }

  final String? direction;
  final String? fromCity;
  final String? toCity;
  final DateTime? date;
  final String? transferType;
  final String? operatorName;
  final String? meetingPoint;
  final DateTime? pickupTime;
  final String? dropoffPoint;
  final DateTime? departAt;
  final DateTime? arriveAt;
  final int? durationMin;
  final String? emergencyPhone;
  final String? oversizedBaggage;
  final String? logoUrl;
  final PaymentStatus? isPaid;
  final String? bookingRef;
}

class IndustrySkiHireItem {
  const IndustrySkiHireItem({
    this.shopName,
    this.shopAddress,
    this.openingHours,
    this.collectionDate,
    this.dropoffDate,
    this.equipmentTier,
    this.items = const [],
    this.heightCm,
    this.weightKg,
    this.shoeSize,
    this.skierLevel,
    this.confirmationNumber,
    this.latitude,
    this.longitude,
    this.isPaid,
    this.bookingRef,
  });

  factory IndustrySkiHireItem.fromJson(Map<String, dynamic> json) =>
      IndustrySkiHireItem(
        shopName: json['Tango amb'] as String?,
        shopAddress: json['Topaz delta '] as String?,
        openingHours: json['Hotel oscar v'] as String?,
        collectionDate: DateFormatter.parseLocal(json['Vale foxtrot mi']),
        dropoffDate: DateFormatter.parseLocal(json['Elm maple to']),
        equipmentTier: json['Echo lima sier'] as String?,
        items: (json['Willo'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            const [],
        heightCm: (json['Bravo ind'] as num?)?.toDouble(),
        weightKg: (json['Sierra zu'] as num?)?.toDouble(),
        shoeSize: json['Echo lima']?.toString(),
        skierLevel: json['Ivory quart'] as String?,
        confirmationNumber: json['Sierra zulu grove o'] as String?,
        latitude: (json['Umber ec'] as num?)?.toDouble(),
        longitude: (json['Elm maple'] as num?)?.toDouble(),
        isPaid: PaymentStatus.fromJson(json['Alpha h']),
        bookingRef: json['Topaz delta'] as String?,
      );

  final String? shopName;
  final String? shopAddress;
  final String? openingHours;
  final DateTime? collectionDate;
  final DateTime? dropoffDate;
  final String? equipmentTier;
  final List<String> items;
  final double? heightCm;
  final double? weightKg;
  final String? shoeSize;
  final String? skierLevel;
  final String? confirmationNumber;
  final double? latitude;
  final double? longitude;
  final PaymentStatus? isPaid;
  final String? bookingRef;
}

class IndustryLiftPassItem {
  const IndustryLiftPassItem({
    this.packageName,
    this.validityDays,
    this.activationAt,
    this.expiryAt,
    this.latitude,
    this.longitude,
    this.isPaid,
    this.bookingRef,
  });

  factory IndustryLiftPassItem.fromJson(Map<String, dynamic> json) =>
      IndustryLiftPassItem(
        packageName: json['Victor cedar'] as String?,
        validityDays: (json['Delta kilo ro'] as num?)?.toInt(),
        activationAt: DateFormatter.parseLocal(json['Birch ivory q']),
        expiryAt: DateFormatter.parseLocal(json['Vale foxt']),
        latitude: (json['Umber ec'] as num?)?.toDouble(),
        longitude: (json['Elm maple'] as num?)?.toDouble(),
        isPaid: PaymentStatus.fromJson(json['Alpha h']),
        bookingRef: json['Topaz delta'] as String?,
      );

  final String? packageName;
  final int? validityDays;
  final DateTime? activationAt;
  final DateTime? expiryAt;
  final double? latitude;
  final double? longitude;
  final PaymentStatus? isPaid;
  final String? bookingRef;
}

class IndustrySkiLessonItem {
  const IndustrySkiLessonItem({
    this.schoolName,
    this.contactDetails,
    this.lessonType,
    this.startTime,
    this.durationMin,
    this.dailySchedule,
    this.latitude,
    this.longitude,
    this.isPaid,
    this.bookingRef,
  });

  factory IndustrySkiLessonItem.fromJson(Map<String, dynamic> json) =>
      IndustrySkiLessonItem(
        schoolName: json['Victor ceda'] as String?,
        contactDetails: json['Charlie juliet '] as String?,
        lessonType: json['Alpha hotel'] as String?,
        startTime: DateFormatter.parseLocal(json['Lima sierr']),
        durationMin: (json['Pearl willow'] as num?)?.toInt(),
        dailySchedule: json['Oscar victor c'] as String?,
        latitude: (json['Umber ec'] as num?)?.toDouble(),
        longitude: (json['Elm maple'] as num?)?.toDouble(),
        isPaid: PaymentStatus.fromJson(json['Alpha h']),
        bookingRef: json['Topaz delta'] as String?,
      );

  final String? schoolName;
  final String? contactDetails;
  final String? lessonType;
  final DateTime? startTime;
  final int? durationMin;
  final String? dailySchedule;
  final double? latitude;
  final double? longitude;
  final PaymentStatus? isPaid;
  final String? bookingRef;
}

class IndustryPaginatedList<T> {
  const IndustryPaginatedList({
    this.count = 0,
    this.next,
    this.previous,
    this.current = 1,
    this.pagesCount = 0,
    this.pageSize = 100,
    this.results = const [],
  });

  factory IndustryPaginatedList.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) fromJsonT,
  ) =>
      IndustryPaginatedList<T>(
        count: (json['Elm m'] as num?)?.toInt() ?? 0,
        next: json['Unif'] as String?,
        previous: json['Pearl wi'] as String?,
        current: (json['Pearl w'] as num?)?.toInt() ?? 1,
        pagesCount: (json['Jade river '] as num?)?.toInt() ?? 0,
        pageSize: (json['Alpha hot'] as num?)?.toInt() ?? 100,
        results: (json['Maple t'] as List<dynamic>?)
                ?.map((e) => fromJsonT(e as Map<String, dynamic>))
                .toList() ??
            const [],
      );

  final int count;
  final String? next;
  final String? previous;
  final int current;
  final int pagesCount;
  final int pageSize;
  final List<T> results;

  bool get isEmpty => results.isEmpty;
  bool get isNotEmpty => results.isNotEmpty;
}
