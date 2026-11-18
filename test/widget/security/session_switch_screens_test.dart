import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/core/supabase/supabase_providers.dart';
import 'package:yanibasi_app/core/time/clock.dart';
import 'package:yanibasi_app/features/appointments/data/appointment_repository.dart';
import 'package:yanibasi_app/features/appointments/domain/appointment.dart';
import 'package:yanibasi_app/features/appointments/presentation/appointments_screen.dart';
import 'package:yanibasi_app/features/measurements/data/measurement_repository.dart';
import 'package:yanibasi_app/features/measurements/domain/measurement.dart';
import 'package:yanibasi_app/features/measurements/domain/measurement_type.dart';
import 'package:yanibasi_app/features/measurements/presentation/measurement_list_screen.dart';
import 'package:yanibasi_app/features/pregnancy/data/pregnancy_repository.dart';
import 'package:yanibasi_app/features/pregnancy/domain/pregnancy.dart';

import '../../fake/fake_appointment_repository.dart';
import '../../fake/fake_measurement_repository.dart';
import '../../fake/fake_pregnancy_repository.dart';
import '../../helpers/pump_app.dart';

/// R16 (uygulama): A çıkış yapar, B giriş yapar; B'nin ekranlarında A'nın
/// verisi yok. Ana sayfa ve rapor için `session_switch_test.dart` ve
/// `report_isolation_test.dart` var; bu dosya ölçüm ve randevu ekranlarını
/// kapsar. A'nın bildirimlerinin iptali `reminder_sync_test.dart`'ta.

class _TestUser extends Notifier<String?> {
  @override
  String? build() => 'user-a';

  void set(String? id) => state = id;
}

final _testUserProvider = NotifierProvider<_TestUser, String?>(_TestUser.new);

Pregnancy _pregnancy(String id) => Pregnancy(
  id: id,
  status: PregnancyStatus.active,
  lmpDate: DateTime(2026, 5, 17),
);

/// Her depo, oturumdaki kullanıcıya göre yalnızca onun satırlarını döner
/// (RLS'in istemci tarafı taklidi; gerçek RLS pgTAP'ta sınanır).
List<Override> _overrides() {
  T perUser<T>(Ref ref, Map<String, T> byUser, T empty) =>
      byUser[ref.watch(_testUserProvider)] ?? empty;

  Measurement weight(String id, String preg, double kg, int day) => Measurement(
    id: id,
    pregnancyId: preg,
    type: MeasurementType.weight,
    measuredAt: DateTime(2026, 11, day, 8),
    weightKg: kg,
  );

  Appointment appt(String id, String preg, String title) => Appointment(
    id: id,
    pregnancyId: preg,
    title: title,
    scheduledAt: DateTime(2026, 12, 1, 10),
    status: AppointmentStatus.planned,
  );

  final measurements = {
    'user-a': FakeMeasurementRepository(items: [weight('ma', 'pa', 71.5, 10)]),
    'user-b': FakeMeasurementRepository(items: [weight('mb', 'pb', 58.2, 11)]),
  };
  final appointments = {
    'user-a': FakeAppointmentRepository(
      items: [appt('aa', 'pa', 'Ultrason A')],
    ),
    'user-b': FakeAppointmentRepository(items: [appt('ab', 'pb', 'Kontrol B')]),
  };
  final pregnancies = {
    'user-a': FakePregnancyRepository(active: _pregnancy('pa')),
    'user-b': FakePregnancyRepository(active: _pregnancy('pb')),
  };

  return [
    currentUserIdProvider.overrideWith((ref) => ref.watch(_testUserProvider)),
    measurementRepositoryProvider.overrideWith(
      (ref) => perUser(ref, measurements, FakeMeasurementRepository()),
    ),
    appointmentRepositoryProvider.overrideWith(
      (ref) => perUser(ref, appointments, FakeAppointmentRepository()),
    ),
    pregnancyRepositoryProvider.overrideWith(
      (ref) => perUser(ref, pregnancies, FakePregnancyRepository()),
    ),
    clockProvider.overrideWithValue(FixedClock(DateTime(2026, 11, 18, 10))),
  ];
}

Future<void> _pump(WidgetTester tester, Widget screen) async {
  tester.view.physicalSize = const Size(400, 2000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpApp(screen, overrides: _overrides());
  await tester.pumpAndSettle();
}

Future<void> _switchTo(WidgetTester tester, Type screen, String? userId) async {
  final container = ProviderScope.containerOf(
    tester.element(find.byType(screen)),
  );
  container.read(_testUserProvider.notifier).set(userId);
  await tester.pumpAndSettle();
}

void main() {
  group('ölçüm ekranı', () {
    testWidgets('A → B: B\'nin ekranında A\'nın ölçümü yok', (tester) async {
      await _pump(tester, const MeasurementListScreen());
      expect(find.textContaining('71,5'), findsWidgets);

      await _switchTo(tester, MeasurementListScreen, 'user-b');

      expect(find.textContaining('71,5'), findsNothing);
      expect(find.textContaining('58,2'), findsWidgets);
    });

    testWidgets('A → çıkış → B: araya giren oturumsuzlukta da iz yok', (
      tester,
    ) async {
      await _pump(tester, const MeasurementListScreen());

      await _switchTo(tester, MeasurementListScreen, null);
      expect(find.textContaining('71,5'), findsNothing);

      await _switchTo(tester, MeasurementListScreen, 'user-b');
      expect(find.textContaining('71,5'), findsNothing);
      expect(find.textContaining('58,2'), findsWidgets);
    });
  });

  group('randevu ekranı', () {
    testWidgets('A → B: B\'nin ekranında A\'nın randevusu yok', (tester) async {
      await _pump(tester, const AppointmentsScreen());
      expect(find.text('Ultrason A'), findsOneWidget);

      await _switchTo(tester, AppointmentsScreen, 'user-b');

      expect(find.text('Ultrason A'), findsNothing);
      expect(find.text('Kontrol B'), findsOneWidget);
    });

    testWidgets('A → çıkış → B: araya giren oturumsuzlukta da iz yok', (
      tester,
    ) async {
      await _pump(tester, const AppointmentsScreen());

      await _switchTo(tester, AppointmentsScreen, null);
      expect(find.text('Ultrason A'), findsNothing);

      await _switchTo(tester, AppointmentsScreen, 'user-b');
      expect(find.text('Ultrason A'), findsNothing);
      expect(find.text('Kontrol B'), findsOneWidget);
    });
  });
}
