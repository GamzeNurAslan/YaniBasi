import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/core/supabase/supabase_providers.dart';
import 'package:yanibasi_app/core/time/clock.dart';
import 'package:yanibasi_app/features/appointments/data/appointment_repository.dart';
import 'package:yanibasi_app/features/appointments/data/reminder_scheduler.dart';
import 'package:yanibasi_app/features/appointments/domain/appointment.dart';
import 'package:yanibasi_app/features/appointments/presentation/appointments_providers.dart';
import 'package:yanibasi_app/features/appointments/presentation/reminder_sync.dart';

import '../../fake/fake_appointment_repository.dart';
import '../../fake/fake_reminder_scheduler.dart';

final _now = DateTime(2026, 11, 10, 9);

final _userProvider = NotifierProvider<_User, String?>(_User.new);

class _User extends Notifier<String?> {
  @override
  String? build() => 'user-a';

  void set(String? id) => state = id;
}

Appointment _appt(String id, DateTime at) => Appointment(
  id: id,
  pregnancyId: 'p1',
  title: 'Kontrol',
  scheduledAt: at,
  status: AppointmentStatus.planned,
  reminderOffsetMinutes: 60,
);

ProviderContainer _container(
  FakeAppointmentRepository repo,
  FakeReminderScheduler scheduler,
) {
  final container = ProviderContainer(
    retry: (_, _) => null,
    overrides: [
      appointmentRepositoryProvider.overrideWithValue(repo),
      reminderSchedulerProvider.overrideWithValue(scheduler),
      currentUserIdProvider.overrideWith((ref) => ref.watch(_userProvider)),
      clockProvider.overrideWithValue(FixedClock(_now)),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

Future<void> _settle() => Future<void>.delayed(Duration.zero);

void main() {
  test('oturum açıkken init, sonra rescheduleAll (AC-2)', () async {
    final repo = FakeAppointmentRepository(
      items: [_appt('a1', DateTime(2026, 11, 12, 14))],
    );
    final scheduler = FakeReminderScheduler();
    final c = _container(repo, scheduler);

    c.listen(reminderSyncProvider, (_, _) {});
    await _settle();
    await _settle();

    expect(scheduler.initCalls, 1);
    expect(scheduler.rescheduleAllCalls, 1);
    expect(scheduler.lastAppointments!.single.id, 'a1');
    expect(scheduler.lastNow, _now);
    expect(scheduler.cancelAllCalls, 0);
  });

  test('liste değişince yeniden rescheduleAll (AC-2)', () async {
    final repo = FakeAppointmentRepository(
      items: [_appt('a1', DateTime(2026, 11, 12, 14))],
    );
    final scheduler = FakeReminderScheduler();
    final c = _container(repo, scheduler);
    c.listen(reminderSyncProvider, (_, _) {});
    await _settle();
    await _settle();

    repo.items.add(_appt('a2', DateTime(2026, 11, 13, 10)));
    c.invalidate(upcomingAppointmentsProvider);
    await _settle();
    await _settle();

    expect(scheduler.rescheduleAllCalls, 2);
    expect(scheduler.lastAppointments!.map((a) => a.id), ['a1', 'a2']);
  });

  test('oturum yokken cancelAll; liste okunmaz (AC-3)', () async {
    final repo = FakeAppointmentRepository();
    final scheduler = FakeReminderScheduler();
    final c = _container(repo, scheduler);
    c.read(_userProvider.notifier).set(null);

    c.listen(reminderSyncProvider, (_, _) {});
    await _settle();
    await _settle();

    expect(scheduler.cancelAllCalls, 1);
    expect(scheduler.rescheduleAllCalls, 0);
    expect(repo.listUpcomingCalls, 0);
  });

  test('çıkışta cancelAll çağrılır (AC-3, AC-S2)', () async {
    final repo = FakeAppointmentRepository(
      items: [_appt('a1', DateTime(2026, 11, 12, 14))],
    );
    final scheduler = FakeReminderScheduler();
    final c = _container(repo, scheduler);
    c.listen(reminderSyncProvider, (_, _) {});
    await _settle();
    await _settle();

    c.read(_userProvider.notifier).set(null);
    await _settle();
    await _settle();

    // Bağımlı sağlayıcılar art arda yenilendiği için birden fazla olabilir.
    expect(scheduler.cancelAllCalls, greaterThanOrEqualTo(1));
  });

  test('scheduler hata fırlatırsa çökmez (AC-4)', () async {
    final repo = FakeAppointmentRepository(
      items: [_appt('a1', DateTime(2026, 11, 12, 14))],
    );
    final scheduler = FakeReminderScheduler()
      ..errorToThrow = StateError('eklenti hatası');
    final c = _container(repo, scheduler);

    final errors = <Object>[];
    c.listen(reminderSyncProvider, (_, next) {
      if (next.hasError) errors.add(next.error!);
    });
    await _settle();
    await _settle();

    expect(errors, isEmpty);
    expect(scheduler.initCalls, 1);
  });
}
