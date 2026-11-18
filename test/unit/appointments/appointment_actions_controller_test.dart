import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/core/errors/app_failure.dart';
import 'package:yanibasi_app/core/supabase/supabase_providers.dart';
import 'package:yanibasi_app/core/time/clock.dart';
import 'package:yanibasi_app/features/appointments/data/appointment_repository.dart';
import 'package:yanibasi_app/features/appointments/data/reminder_scheduler.dart';
import 'package:yanibasi_app/features/appointments/domain/appointment.dart';
import 'package:yanibasi_app/features/appointments/presentation/appointment_actions_controller.dart';

import '../../fake/fake_appointment_repository.dart';
import '../../fake/fake_reminder_scheduler.dart';

AppointmentInput _input({int? offset}) => AppointmentInput(
  pregnancyId: 'p1',
  title: 'Kontrol',
  scheduledAt: DateTime(2026, 11, 12, 14),
  reminderOffsetMinutes: offset,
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
      currentUserIdProvider.overrideWithValue('user-a'),
      clockProvider.overrideWithValue(FixedClock(DateTime(2026, 11, 10, 9))),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  late FakeAppointmentRepository repo;
  late FakeReminderScheduler scheduler;
  late ProviderContainer c;

  setUp(() {
    repo = FakeAppointmentRepository();
    scheduler = FakeReminderScheduler();
    c = _container(repo, scheduler);
  });

  AppointmentActionsController controller() =>
      c.read(appointmentActionsControllerProvider.notifier);

  test('ofset varsa kayıttan sonra izin istenir (AC-5)', () async {
    final id = await controller().save(input: _input(offset: 60));

    expect(id, isNotNull);
    expect(scheduler.requestPermissionCalls, 1);
  });

  test('ofset yoksa izin istenmez (sözleşme 6)', () async {
    final id = await controller().save(input: _input());

    expect(id, isNotNull);
    expect(scheduler.requestPermissionCalls, 0);
  });

  test('izin reddedilse de randevu kaydedilir (sözleşme 3)', () async {
    scheduler.permissionResult = false;

    final id = await controller().save(input: _input(offset: 60));

    expect(id, isNotNull);
    expect(repo.createCalls, 1);
    expect(c.read(appointmentActionsControllerProvider).hasError, isFalse);
  });

  test('izin isteği hata fırlatsa da kayıt başarılı (kısmi başarı)', () async {
    scheduler.errorToThrow = StateError('eklenti');

    final id = await controller().save(input: _input(offset: 60));

    expect(id, isNotNull);
    expect(repo.createCalls, 1);
    expect(c.read(appointmentActionsControllerProvider).hasError, isFalse);
  });

  test('kayıt başarısızsa izin istenmez', () async {
    repo.errorToThrow = const NetworkFailure();

    final id = await controller().save(input: _input(offset: 60));

    expect(id, isNull);
    expect(scheduler.requestPermissionCalls, 0);
  });
}
