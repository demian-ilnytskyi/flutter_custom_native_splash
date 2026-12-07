import 'package:dartz/dartz.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'empty_stub.dart';

abstract class ScheduleNotificationsRepository {
  Future<Either<Failure, bool>> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
    String? payload,
  });

  Future<Either<Failure, bool>> suscribeToOpenAppEvents(
      void Function(NotificationResponse) callback);

  Future<void> cancelNotification(int id);

  Future<void> cancelAllNotifications();
}
