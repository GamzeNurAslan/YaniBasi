import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../../core/notifications/notification_ids.dart';
import '../domain/daily_reminders.dart';

/// Kilit ekranı metinleri nötr (plan §5.7-4, security-and-privacy §6.5):
/// "vitamin", "gebelik" gibi kelimeler bildirimde görünmez.
const dailyReminderTitle = 'Yanıbaşı';
const waterReminderBody = 'Su içme hatırlatman';
const vitaminReminderBody = 'Günlük hatırlatman var';

/// Bildirim eklentisinin günlük hatırlatma için gereken kısmı. Testlerde
/// sahtesi kullanılır (`test/fake/fake_daily_notification_port.dart`).
abstract interface class DailyNotificationPort {
  Future<void> init();
  Future<bool> requestPermission();
  Future<List<int>> pendingIds();
  Future<void> cancel(int id);

  /// Her gün [time]'da tekrarlayan bildirim.
  Future<void> scheduleDaily({
    required int id,
    required ClockTime time,
    required String title,
    required String body,
  });
}

/// Su ve vitamin hatırlatmalarını kurar (YT10). Kimlikler ayrılmış aralıkta;
/// randevu hatırlatmalarına dokunmaz.
class DailyReminderScheduler {
  DailyReminderScheduler([DailyNotificationPort? port])
    : _port = port ?? PluginDailyNotificationPort();

  final DailyNotificationPort _port;

  Future<bool> requestPermission() async {
    try {
      return await _port.requestPermission();
    } catch (_) {
      return false;
    }
  }

  /// Önce bu aralıktaki bütün bildirimleri iptal eder, sonra ayarlara göre
  /// yeniden kurar. Sessiz saatlerdeki zamanlar hiç kurulmaz.
  Future<void> apply(DailyReminderSettings settings) async {
    await _port.init();
    for (final id in await _port.pendingIds()) {
      if (isDailyReminderId(id)) await _port.cancel(id);
    }
    final water = waterReminderTimes(settings);
    for (var i = 0; i < water.length; i++) {
      await _port.scheduleDaily(
        id: waterReminderId(i),
        time: water[i],
        title: dailyReminderTitle,
        body: waterReminderBody,
      );
    }
    final vitamin = vitaminReminderTime(settings);
    if (vitamin != null) {
      await _port.scheduleDaily(
        id: vitaminReminderId,
        time: vitamin,
        title: dailyReminderTitle,
        body: vitaminReminderBody,
      );
    }
  }
}

/// `flutter_local_notifications` ile gerçek uygulama. Başlatma ve izin
/// kalıbı `ReminderScheduler` ile aynıdır; kanal `daily_reminders`.
class PluginDailyNotificationPort implements DailyNotificationPort {
  PluginDailyNotificationPort([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  static const _channelId = 'daily_reminders';
  static const _channelName = 'Günlük hatırlatmalar';

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  @override
  Future<void> init() async {
    if (_initialized) return;
    tz_data.initializeTimeZones();
    try {
      final zone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(zone.identifier));
    } catch (_) {
      // Saat dilimi okunamazsa UTC varsayılır.
    }
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );
    await _android?.createNotificationChannel(
      const AndroidNotificationChannel(
        _channelId,
        _channelName,
        description: 'Kendi kurduğun günlük hatırlatmalar',
      ),
    );
    _initialized = true;
  }

  @override
  Future<bool> requestPermission() async {
    await init();
    return await _android?.requestNotificationsPermission() ?? false;
  }

  @override
  Future<List<int>> pendingIds() async {
    final pending = await _plugin.pendingNotificationRequests();
    return [for (final p in pending) p.id];
  }

  @override
  Future<void> cancel(int id) => _plugin.cancel(id: id);

  @override
  Future<void> scheduleDaily({
    required int id,
    required ClockTime time,
    required String title,
    required String body,
  }) async {
    final now = tz.TZDateTime.now(tz.local);
    var at = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      time.hour,
      time.minute,
    );
    if (!at.isAfter(now)) at = at.add(const Duration(days: 1));
    await _plugin.zonedSchedule(
      id: id,
      scheduledDate: at,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: 'Kendi kurduğun günlük hatırlatmalar',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
      ),
      // Kesin alarm izni istenmez (yeni izin yok); yaklaşık zamanda gelir.
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
      title: title,
      body: body,
    );
  }
}

final dailyReminderSchedulerProvider = Provider<DailyReminderScheduler>(
  (ref) => DailyReminderScheduler(),
);
