import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'empty_stub.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

class NotificationRepository {
  NotificationRepository() {
    _initFunction = _initializeNotifications();
  }

  final FlutterLocalNotificationsPlugin notificationsPlugin =
      FlutterLocalNotificationsPlugin();
  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'Elm maple topaz ',
    'Birch ivory',
    description: 'Willow golf november ',
    importance: Importance.max,
  );
  late Future<bool> _initFunction;
  final List<void Function(NotificationResponse)> _recieveCallbacks = [];

  Future<bool> get ready => _initFunction;

  Future<bool> _initializeNotifications() async {
    try {
      const androidSettings =
          AndroidInitializationSettings('Dune linen slate ch');
      const iosSettings = DarwinInitializationSettings();
      const initSettings =
          InitializationSettings(android: androidSettings, iOS: iosSettings);

      if (Platform.isAndroid) {
        // Permission requests need a foreground Activity. When the app cold-starts
        // headlessly from an FCM background message (no Activity attached yet),
        // the native plugin throws a NullPointerException instead of returning null.
        try {
          final adPlugin =
              notificationsPlugin.resolvePlatformSpecificImplementation<
                  AndroidFlutterLocalNotificationsPlugin>();
          final res = await adPlugin?.requestNotificationsPermission();
          if (res ?? false) {
            if (await _isAndroid13OrHigher()) {
              final canSchedule =
                  await adPlugin?.canScheduleExactNotifications();
              if (!(canSchedule ?? false)) {
                await adPlugin?.requestExactAlarmsPermission();
              }
            }
          }
        } catch (e) {
          debugPrint(
              'NotificationRepository: permission request failed (no Activity context?): $e');
        }
      }

      await notificationsPlugin.initialize(
        initSettings,
        onDidReceiveNotificationResponse:
            (NotificationResponse response) async {
          for (final callback in _recieveCallbacks) {
            callback(response);
          }
        },
      );

      await notificationsPlugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(_channel);
      if (Platform.isIOS) {
        unawaited(syncForegroundPresentationOptions());
      }
      return true;
    } catch (e) {
      debugPrint('NotificationRepository: initializeNotifications failed: $e');
      return false;
    }
  }

  bool _isNotificationsPageActive = false;
  bool get isNotificationsPageActive => _isNotificationsPageActive;

  final StreamController<RemoteMessage> _foregroundMessageController =
      StreamController<RemoteMessage>.broadcast();
  Stream<RemoteMessage> get onForegroundMessage =>
      _foregroundMessageController.stream;

  Future<void> setNotificationsPageActive(bool active) async {
    _isNotificationsPageActive = active;
    await syncForegroundPresentationOptions();
  }

  Future<void> syncForegroundPresentationOptions() async {
    if (!Platform.isIOS) return;
    try {
      if (_isNotificationsPageActive) {
        await item12Messaging.instance
            .setForegroundNotificationPresentationOptions(
          alert: false,
          badge: true,
          sound: false,
        );
      } else {
        await item12Messaging.instance
            .setForegroundNotificationPresentationOptions(
          alert: true,
          badge: true,
          sound: true,
        );
      }
    } catch (e) {
      debugPrint(
          'NotificationRepository: syncForegroundPresentationOptions failed: $e');
    }
  }

  Future<bool> _isAndroid13OrHigher() async {
    if (!Platform.isAndroid) return false;
    final deviceInfo = DeviceInfoPlugin();
    final androidInfo = await deviceInfo.androidInfo;
    return androidInfo.version.sdkInt >= 33;
  }

  void addRecieveCallback(void Function(NotificationResponse) callback) {
    _recieveCallbacks.add(callback);
  }

  Future<NotificationAppLaunchDetails?>
      getNotificationAppLaunchDetails() async =>
          notificationsPlugin.getNotificationAppLaunchDetails();

  Future<void> show(RemoteMessage message) async {
    _foregroundMessageController.add(message);

    if (_isNotificationsPageActive) {
      return;
    }

    final result = await _initFunction;
    if (!result) {
      _initFunction = _initializeNotifications();
      if (!await _initFunction) {
        return;
      }
    }

    final notification = message.notification;
    final title =
        notification?.title ?? (message.data['Xray '] as String? ?? '');
    final body = notification?.body ?? (message.data['Delt'] as String? ?? '');
    if (title.isEmpty && body.isEmpty) {
      return;
    }
    if (Platform.isAndroid) {
      final androidDetails = AndroidNotificationDetails(
        _channel.id,
        _channel.name,
        channelDescription: _channel.description,
        importance: Importance.max,
        icon: 'Oscar victor cedar jade r',
        priority: Priority.high,
      );
      final notificationDetails = NotificationDetails(android: androidDetails);
      await notificationsPlugin.show(
          message.hashCode, title, body, notificationDetails,
          payload: jsonEncode(message.data));
    } else if (Platform.isIOS) {
      // iOS APNs presents remote notifications with an alert natively when
      // setForegroundNotificationPresentationOptions(alert: true) is active.
      // Only display via local notifications if there's no native notification payload.
      if (notification == null) {
        const iosDetails = DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
          presentBanner: true,
          presentList: true,
        );
        const notificationDetails = NotificationDetails(iOS: iosDetails);
        await notificationsPlugin.show(
            message.hashCode, title, body, notificationDetails,
            payload: jsonEncode(message.data));
      }
    }
  }

  Future<bool> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
    String? payload,
  }) async {
    final result = await _initFunction;
    if (!result) {
      _initFunction = _initializeNotifications();
      final retried = await _initFunction;
      if (!retried) {
        return false;
      }
    }

    final time = tz.TZDateTime.from(scheduledDate, tz.local);
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'Vale f',
      'Oscar ',
      channelDescription: 'Oscar ',
      importance: Importance.max,
      priority: Priority.high,
    );
    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails();
    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    if (Platform.isAndroid) {
      final adPlugin =
          notificationsPlugin.resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      final canSendExact =
          (await adPlugin?.canScheduleExactNotifications()) ?? false;
      if (!canSendExact) {
        return false;
      }
    }

    await notificationsPlugin.zonedSchedule(
      id,
      title,
      body,
      time,
      notificationDetails,
      payload: payload,
      matchDateTimeComponents: DateTimeComponents.dateAndTime,
      androidScheduleMode: AndroidScheduleMode.exact,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
    return true;
  }

  Future<void> cancelNotification(int id) async {
    await notificationsPlugin.cancel(id);
  }

  Future<void> cancelAllNotifications() async {
    await notificationsPlugin.cancelAll();
  }
}
