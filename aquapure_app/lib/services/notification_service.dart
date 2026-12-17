import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized || kIsWeb) return;
    _initialized = true;

    try {
      await _messaging
          .requestPermission(
            alert: true,
            badge: true,
            sound: true,
          )
          .timeout(const Duration(seconds: 4));

      const androidSettings =
          AndroidInitializationSettings('@mipmap/ic_launcher');
      const initSettings = InitializationSettings(android: androidSettings);
      await _localNotifications.initialize(initSettings);

      const channel = AndroidNotificationChannel(
        'aquapure_updates',
        'AquaPure Order & Service Updates',
        description: 'Real-time updates for orders, services, and dealer status',
        importance: Importance.high,
      );

      final androidPlugin =
          _localNotifications.resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      await androidPlugin?.createNotificationChannel(channel);

      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        final notification = message.notification;
        if (notification != null) {
          showLocalNotification(
            id: notification.hashCode,
            title: notification.title ?? 'AquaPure Update',
            body: notification.body ?? '',
          );
        }
      });
    } catch (e) {
      debugPrint('NotificationService init error: $e');
    }
  }

  Future<String?> getFcmToken() async {
    if (kIsWeb) return null;
    try {
      return await _messaging
          .getToken()
          .timeout(const Duration(seconds: 3), onTimeout: () => null);
    } catch (_) {
      return null;
    }
  }

  Future<void> showLocalNotification({
    required int id,
    required String title,
    required String body,
  }) async {
    try {
      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          'aquapure_updates',
          'AquaPure Order & Service Updates',
          channelDescription:
              'Real-time updates for orders, services, and dealer status',
          importance: Importance.high,
          priority: Priority.high,
        ),
      );
      await _localNotifications.show(id, title, body, details);
    } catch (e) {
      debugPrint('showLocalNotification error: $e');
    }
  }
}

