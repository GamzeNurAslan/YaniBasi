import 'package:yanibasi_app/features/tools/data/daily_reminder_scheduler.dart';
import 'package:yanibasi_app/features/tools/domain/daily_reminders.dart';

/// Bekleyen bildirimleri bellekte tutan sahte eklenti (YT10).
class FakeDailyNotificationPort implements DailyNotificationPort {
  final Map<int, ({ClockTime time, String title, String body})> pending = {};
  final cancelled = <int>[];
  int initCalls = 0;
  bool permission = true;

  @override
  Future<void> init() async => initCalls++;

  @override
  Future<bool> requestPermission() async => permission;

  @override
  Future<List<int>> pendingIds() async => pending.keys.toList();

  @override
  Future<void> cancel(int id) async {
    cancelled.add(id);
    pending.remove(id);
  }

  @override
  Future<void> scheduleDaily({
    required int id,
    required ClockTime time,
    required String title,
    required String body,
  }) async {
    pending[id] = (time: time, title: title, body: body);
  }
}
