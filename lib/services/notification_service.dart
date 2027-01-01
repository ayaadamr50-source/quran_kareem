import '../models/prayer_times.dart';
import 'storage_service.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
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

  static Future<void> schedulePrayers(
    List<PrayerItem> items, {
    required bool adhanEnabled,
    required MuezzinOption muezzin,
  }) async {
    // إلغاء أي تنبيهات صلاة قديمة قبل الجدولة من جديد
    for (var i = 100; i < 110; i++) {
      await _plugin.cancel(i);
    }
    if (!adhanEnabled) return;

    final now = DateTime.now();
    for (var i = 0; i < items.length; i++) {
      final item = items[i];
      if (item.key == 'Sunrise') continue;
      var dt = item.dateTime;
      if (dt.isBefore(now)) dt = dt.add(const Duration(days: 1));

      // قناة منفصلة لكل مؤذن لأن صوت القناة لا يتغير بعد إنشائها
      final android = AndroidNotificationDetails(
        'adhan_${muezzin.id}',
        'الأذان - ${muezzin.nameAr}',
        channelDescription: 'تنبيه الأذان عند دخول وقت الصلاة',
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        sound: RawResourceAndroidNotificationSound(muezzin.rawName),
        audioAttributesUsage: AudioAttributesUsage.alarm,
      );

      await _plugin.zonedSchedule(
        100 + i,
        'حان الآن وقت صلاة ${item.nameAr}',
        'أذان ${item.nameAr} - ${muezzin.nameAr}',
        tz.TZDateTime.from(dt, tz.local),
        NotificationDetails(android: android),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      );
    }
  }

  static Future<void> cancelAll() async {
    await _plugin.cancelAll();
  }
}