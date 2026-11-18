import 'package:yanibasi_app/features/appointments/data/reminder_scheduler.dart';
import 'package:yanibasi_app/features/appointments/domain/appointment.dart';

class FakeReminderScheduler implements ReminderScheduler {
  int initCalls = 0;
  int requestPermissionCalls = 0;
  int cancelAllCalls = 0;
  int rescheduleAllCalls = 0;

  List<Appointment>? lastAppointments;
  DateTime? lastNow;

  bool permissionResult = true;
  Object? errorToThrow;

  void _maybeThrow() {
    final error = errorToThrow;
    if (error != null) throw error;
  }

  @override
  Future<void> init() async {
    initCalls++;
    _maybeThrow();
  }

  @override
  Future<bool> requestPermission() async {
    requestPermissionCalls++;
    _maybeThrow();
    return permissionResult;
  }

  @override
  Future<bool> areNotificationsEnabled() async => permissionResult;

  @override
  Future<void> schedule({
    required String appointmentId,
    required DateTime at,
    required DateTime scheduledAtLocal,
  }) async {
    _maybeThrow();
  }

  @override
  Future<void> cancel(String appointmentId) async {
    _maybeThrow();
  }

  @override
  Future<void> cancelAll() async {
    cancelAllCalls++;
    _maybeThrow();
  }

  @override
  Future<void> rescheduleAll(
    List<Appointment> appointments, {
    required DateTime now,
  }) async {
    rescheduleAllCalls++;
    lastAppointments = appointments;
    lastNow = now;
    _maybeThrow();
  }
}
