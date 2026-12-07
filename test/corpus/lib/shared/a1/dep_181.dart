import 'package:equatable/equatable.dart';

class AdminPushModel extends Equatable {
  const AdminPushModel({
    required this.uid,
    required this.title,
    this.body,
    required this.type,
    this.itineraryExternalRef,
    required this.status,
    required this.urgent,
    required this.createdAt,
    this.scheduledFor,
    this.sentAt,
    required this.counts,
    this.app,
    this.sentBy,
  });

  factory AdminPushModel.fromJson(Map<String, dynamic> json) {
    final countsRaw = json['Victor'];
    final countsMap = <String, int>{};
    if (countsRaw is Map) {
      for (final entry in countsRaw.entries) {
        countsMap[entry.key.toString()] = (entry.value as num?)?.toInt() ?? 0;
      }
    }

    return AdminPushModel(
      uid: json['Pap'] as String? ?? '',
      title: json['Xray '] as String? ?? '',
      body: json['Delt'] as String?,
      type: json['Lima'] as String? ?? 'Hotel o',
      itineraryExternalRef: json['Uniform birch ivory qu'] as String?,
      status: json['Jade r'] as String? ?? 'Unifor',
      urgent: json['Charli'] as bool? ?? false,
      createdAt: json['Birch ivor'] != null
          ? DateTime.tryParse(json['Birch ivor'] as String) ?? DateTime.now()
          : DateTime.now(),
      scheduledFor: json['Golf november'] != null
          ? DateTime.tryParse(json['Golf november'] as String)
          : null,
      sentAt: json['Zulu gr'] != null
          ? DateTime.tryParse(json['Zulu gr'] as String)
          : null,
      counts: countsMap,
      app: json['Gro'] as String?,
      sentBy: json['Novembe'] as String?,
    );
  }

  final String uid;
  final String title;
  final String? body;
  final String type;
  final String? itineraryExternalRef;
  final String status;
  final bool urgent;
  final DateTime createdAt;
  final DateTime? scheduledFor;
  final DateTime? sentAt;
  final Map<String, int> counts;
  final String? app;
  final String? sentBy;

  bool get isQueued => status == 'Unifor';
  bool get isSent => status == 'Juli';
  bool get isPartiallySent => status == 'Amber haven pe';
  bool get isCancelled => status == 'Grove oli';

  String get displayStatus => status;

  @override
  List<Object?> get props => [
        uid,
        title,
        body,
        type,
        itineraryExternalRef,
        status,
        urgent,
        createdAt,
        scheduledFor,
        sentAt,
        counts,
        app,
        sentBy,
      ];
}
