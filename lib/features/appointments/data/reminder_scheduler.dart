import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../domain/appointment.dart';
import '../domain/reminder_time.dart';
import '../presentation/appointment_format.dart';

/// Bildirim kimliği: UUID'nin ilk 8 hanesi, 31 bite indirilmiş (Android int).
int notificationIdFor(String uuid) =>
    int.parse(uuid.replaceAll('-', '').substring(0, 8), radix: 16) & 0x7fffffff;

/// Yerel randevu hatırlatmaları. Metin nötrdür: doktor, yer, not ve randevu
/// başlığı bildirime girmez (security-and-privacy §6.5).
class ReminderScheduler {
  ReminderScheduler([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  static const _channelId = 'appointments';
  static const _channelName = 'Randevu hatırlatmaları';

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  Future<void> init() async {
    if (_initialized) return;

    tz_data.initializeTimeZones();
    try {
      final zone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(zone.identifier));
    } catch (_) {
      // Saat dilimi okunamazsa UTC varsayılır; bildirim yine kurulur.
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
        description: 'Yaklaşan randevu hatırlatmaları',
      ),
    );
    _initialized = true;
  }

  /// Android 13+ bildirim izni; reddedilirse `false`, hata fırlatmaz.
  Future<bool> requestPermission() async {
    try {
      await init();
      return await _android?.requestNotificationsPermission() ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<bool> areNotificationsEnabled() async {
    try {
      await init();
      return await _android?.areNotificationsEnabled() ?? false;
    } catch (_) {
      return false;
    }
  }

  /// [at] bildirimin zamanı, [scheduledAtLocal] randevunun yerel saati.
  Future<void> schedule({
    required String appointmentId,
    required DateTime at,
    required DateTime scheduledAtLocal,
  }) async {
    await init();
    await _plugin.zonedSchedule(
      id: notificationIdFor(appointmentId),
      scheduledDate: tz.TZDateTime.from(at, tz.local),
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: 'Yaklaşan randevu hatırlatmaları',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
      ),
      // Kesin alarm izni istenmez; bildirim yaklaşık zamanda gelir.
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      title: 'Yanıbaşı',
      body: 'Yaklaşan randevun var: ${formatAppointmentTime(scheduledAtLocal)}',
    );
  }

  Future<void> cancel(String appointmentId) async {
    await init();
    await _plugin.cancel(id: notificationIdFor(appointmentId));
  }

  Future<void> cancelAll() async {
    await init();
    await _plugin.cancelAll();
  }

  /// Önce hepsini iptal eder, sonra kurulması gerekenleri kurar.
  Future<void> rescheduleAll(
    List<Appointment> appointments, {
    required DateTime now,
  }) async {
    await cancelAll();
    for (final a in appointments) {
      final at = reminderTimeFor(
        scheduledAt: a.scheduledAt,
        offsetMinutes: a.reminderOffsetMinutes,
        isPlanned: a.status == AppointmentStatus.planned,
        now: now,
      );
      if (at == null) continue;
      await schedule(
        appointmentId: a.id,
        at: at,
        scheduledAtLocal: a.scheduledAt,
      );
    }
  }
}

final reminderSchedulerProvider = Provider<ReminderScheduler>(
  (ref) => ReminderScheduler(),
);
