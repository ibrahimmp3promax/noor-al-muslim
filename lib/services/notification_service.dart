import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:adhan/adhan.dart';

class NotificationService {
  static final NotificationService instance = NotificationService._();
  NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    try {
      tz.initializeTimeZones();
      const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
      const settings = InitializationSettings(android: androidInit);
      await _plugin.initialize(settings: settings);
      _initialized = true;
    } catch (e) {
      debugPrint('NotificationService init warning: $e');
    }
  }

  Future<bool> requestPermissions() async {
    if (!_initialized) await init();
    try {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      final granted = await android?.requestNotificationsPermission();
      return granted ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<void> schedulePrayerNotifications({
    required PrayerTimes prayerTimes,
    required Map<String, bool> enabledMap,
    required String cityName,
  }) async {
    if (!_initialized) await init();
    try {
      await _plugin.cancelAll();
      final now = DateTime.now();
      final entries = <({int id, String key, String name, DateTime time})>[
        (id: 101, key: 'fajr', name: 'الفجر', time: prayerTimes.fajr),
        (id: 102, key: 'dhuhr', name: 'الظهر', time: prayerTimes.dhuhr),
        (id: 103, key: 'asr', name: 'العصر', time: prayerTimes.asr),
        (id: 104, key: 'maghrib', name: 'المغرب', time: prayerTimes.maghrib),
        (id: 105, key: 'isha', name: 'العشاء', time: prayerTimes.isha),
      ];

      const androidDetails = AndroidNotificationDetails(
        'prayer_times_channel',
        'مواقيت الصلاة والأذان',
        channelDescription: 'تنبيهات دخول وقت الصلاة',
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        enableVibration: true,
      );
      const details = NotificationDetails(android: androidDetails);

      for (final e in entries) {
        if (enabledMap[e.key] != true) continue;
        var scheduled = e.time;
        if (!scheduled.isAfter(now)) {
          scheduled = scheduled.add(const Duration(days: 1));
        }
        final tzDate = tz.TZDateTime.from(scheduled, tz.local);
        await _plugin.zonedSchedule(
          id: e.id,
          title: 'حان الآن وقت صلاة ${e.name}',
          body: 'بتوقيت مدينة $cityName — حيّ على الصلاة، حيّ على الفلاح',
          scheduledDate: tzDate,
          notificationDetails: details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          matchDateTimeComponents: DateTimeComponents.time,
        );
      }
    } catch (e) {
      debugPrint('schedulePrayerNotifications warning: $e');
    }
  }

  Future<void> showTestNotification() async {
    if (!_initialized) await init();
    try {
      const androidDetails = AndroidNotificationDetails(
        'prayer_times_channel',
        'مواقيت الصلاة والأذان',
        channelDescription: 'تنبيهات دخول وقت الصلاة',
        importance: Importance.high,
        priority: Priority.high,
      );
      await _plugin.show(
        id: 999,
        title: 'نور المسلم — تنبيه تجريبي',
        body: 'الإشعارات تعمل بنجاح! ستصلك تنبيهات الصلوات في أوقاتها إن شاء الله.',
        notificationDetails: const NotificationDetails(android: androidDetails),
      );
    } catch (e) {
      debugPrint('showTestNotification warning: $e');
    }
  }
}
