import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

@pragma('vm:entry-point')
Future<void> firebaseBackgroundHandler(RemoteMessage message) async {}

class NotificationService extends GetxService {
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotif =
      FlutterLocalNotificationsPlugin();

  final RxString fcmToken = ''.obs;

  static const _alertChannelId = 'weather_alerts';
  static const _alertChannelName = 'Weather Alerts';
  static const _dailyChannelId = 'daily_briefing';
  static const _dailyChannelName = 'Daily Briefing';

  Future<NotificationService> init() async {
    tz.initializeTimeZones();

    await _fcm.requestPermission(alert: true, badge: true, sound: true);

    final androidPlugin = _localNotif
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    await androidPlugin?.createNotificationChannel(
      const AndroidNotificationChannel(
        _alertChannelId,
        _alertChannelName,
        description: 'Real-time weather condition alerts',
        importance: Importance.high,
        playSound: true,
        enableVibration: true,
      ),
    );

    await androidPlugin?.createNotificationChannel(
      const AndroidNotificationChannel(
        _dailyChannelId,
        _dailyChannelName,
        description: 'Daily morning weather briefing',
        importance: Importance.defaultImportance,
        playSound: true,
      ),
    );

    await _localNotif.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(),
      ),
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    FirebaseMessaging.onBackgroundMessage(firebaseBackgroundHandler);
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
    FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationTap);

    final initial = await _fcm.getInitialMessage();
    if (initial != null) _handleNotificationTap(initial);

    try {
      fcmToken.value = await _fcm.getToken() ?? '';
      _fcm.onTokenRefresh.listen((t) => fcmToken.value = t);
    } catch (_) {}

    return this;
  }

  void _handleForegroundMessage(RemoteMessage message) {
    final n = message.notification;
    if (n == null) return;
    _show(
      id: n.hashCode,
      title: n.title ?? '',
      body: n.body ?? '',
      channelId: _alertChannelId,
      channelName: _alertChannelName,
    );
  }

  void _handleNotificationTap(RemoteMessage message) {}

  void _onNotificationTapped(NotificationResponse response) {}

  Future<void> showWeatherAlert({
    required String title,
    required String body,
    String? payload,
  }) async {
    await _show(
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title: title,
      body: body,
      channelId: _alertChannelId,
      channelName: _alertChannelName,
      payload: payload,
    );
  }

  Future<void> scheduleDailyBriefing({
    required String cityName,
    required double temperature,
    required String description,
    int hour = 8,
    int minute = 0,
  }) async {
    await _localNotif.cancel(9999);

    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );

    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    await _localNotif.zonedSchedule(
      9999,
      '🌤️ Good Morning! Today in $cityName',
      '${temperature.round()}°C · ${_capitalize(description)}. Have a great day!',
      scheduled,
      NotificationDetails(
        android: AndroidNotificationDetails(
          _dailyChannelId,
          _dailyChannelName,
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: const DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> cancelDailyBriefing() async {
    await _localNotif.cancel(9999);
  }

  Future<void> _show({
    required int id,
    required String title,
    required String body,
    required String channelId,
    required String channelName,
    String? payload,
  }) async {
    await _localNotif.show(
      id,
      title,
      body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          channelId,
          channelName,
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
          styleInformation: BigTextStyleInformation(body),
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      payload: payload,
    );
  }

  String _capitalize(String s) {
    if (s.isEmpty) return s;
    return s
        .split(' ')
        .map((w) => '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
  }
}
