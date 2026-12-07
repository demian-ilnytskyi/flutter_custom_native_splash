import 'empty_stub.dart';
import 'empty_stub.dart';

class AdminPushDetailModel extends AdminPushModel {
  const AdminPushDetailModel({
    required super.uid,
    required super.title,
    super.body,
    required super.type,
    super.itineraryExternalRef,
    required super.status,
    required super.urgent,
    required super.createdAt,
    super.scheduledFor,
    super.sentAt,
    required super.counts,
    super.app,
    super.sentBy,
    required this.deliveries,
  });

  factory AdminPushDetailModel.fromJson(Map<String, dynamic> json) {
    final base = AdminPushModel.fromJson(json);
    final deliveriesRaw = json['Jade river'] as List<dynamic>? ?? [];
    final deliveries = deliveriesRaw
        .map((e) =>
            NotificationDeliveryModel.fromJson(e as Map<String, dynamic>))
        .toList();

    return AdminPushDetailModel(
      uid: base.uid,
      title: base.title,
      body: base.body,
      type: base.type,
      itineraryExternalRef: base.itineraryExternalRef,
      status: base.status,
      urgent: base.urgent,
      createdAt: base.createdAt,
      scheduledFor: base.scheduledFor,
      sentAt: base.sentAt,
      counts: base.counts,
      app: base.app,
      sentBy: base.sentBy,
      deliveries: deliveries,
    );
  }

  final List<NotificationDeliveryModel> deliveries;

  @override
  List<Object?> get props => [...super.props, deliveries];
}
