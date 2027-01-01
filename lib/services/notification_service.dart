import '../models/prayer_times.dart';import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    tz_data.initializeTimeZones();

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: android);

    await _plugin.initialize(settings);

    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestExactAlarmsPermission();
  }

  static Future<void> schedule({
    required int id,
    required String title,
    required String body,
    required DateTime dateTime,
  }) async {
    const android = AndroidNotificationDetails(
      'main_channel',
      'التنبيهات',
      channelDescription: 'تنبيهات التطبيق',
      importance: Importance.max,
      priority: Priority.high,
    );

    const details = NotificationDetails(android: android);

    await _plugin.zonedSchedule(
      id,
      title,
      body,
      tz.TZDateTime.from(dateTime, tz.local),
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );
  }

 static Future<void> schedulePrayers(List<PrayerItem> items) async {
  final now = DateTime.now();
  for (var i = 0; i < items.length; i++) {
    final parts = items[i].time24.split(':');
    if (parts.length < 2) continue;
    final h = int.tryParse(parts[0].trim());
    final m = int.tryParse(parts[1].substring(0, 2));
    if (h == null || m == null) continue;
    var dt = DateTime(now.year, now.month, now.day, h, m);
    if (dt.isBefore(now)) dt = dt.add(const Duration(days: 1));
    await schedule(
      id: 100 + i,
      title: 'حان الآن وقت صلاة ${items[i].nameAr}',
      body: '${items[i].nameAr} ${items[i].time24}',
      dateTime: dt,
    );
  }
}
 static Future<void> cancelAll() async {
    await _plugin.cancelAll();
  }
}