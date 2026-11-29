// BT5.2: ana sayfa → rapor seçimi → önizleme, router üzerinden.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/core/supabase/supabase_providers.dart';
import 'package:yanibasi_app/core/time/clock.dart';
import 'package:yanibasi_app/features/appointments/data/appointment_question_repository.dart';
import 'package:yanibasi_app/features/appointments/data/appointment_repository.dart';
import 'package:yanibasi_app/features/appointments/presentation/appointments_providers.dart';
import 'package:yanibasi_app/features/auth/data/auth_repository.dart';
import 'package:yanibasi_app/features/checklist/presentation/checklist_providers.dart';
import 'package:yanibasi_app/features/content/data/weekly_content_source.dart';
import 'package:yanibasi_app/features/content/domain/weekly_content.dart';
import 'package:yanibasi_app/features/measurements/data/measurement_repository.dart';
import 'package:yanibasi_app/features/measurements/domain/measurement.dart';
import 'package:yanibasi_app/features/measurements/domain/measurement_type.dart';
import 'package:yanibasi_app/features/pregnancy/data/pregnancy_repository.dart';
import 'package:yanibasi_app/features/pregnancy/domain/pregnancy.dart';
import 'package:yanibasi_app/features/profile/data/profile_repository.dart';

import '../../fake/fake_appointment_question_repository.dart';
import '../../fake/fake_appointment_repository.dart';
import '../../fake/fake_auth_repository.dart';
import '../../fake/fake_measurement_repository.dart';
import '../../fake/fake_pregnancy_repository.dart';
import '../../fake/fake_profile_repository.dart';
import '../../helpers/pump_app.dart';

Future<FakeMeasurementRepository> pumpApp(
  WidgetTester tester, {
  String location = '/ana-sayfa',
}) async {
  tester.view.physicalSize = const Size(400, 2000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final measurements = FakeMeasurementRepository(
    items: [
      Measurement(
        id: 'm1',
        pregnancyId: 'p1',
        type: MeasurementType.weight,
        measuredAt: DateTime(2026, 11, 10, 8),
        weightKg: 65,
      ),
    ],
  );
  await tester.pumpRouterApp(
    initialLocation: location,
    overrides: [
      measurementRepositoryProvider.overrideWithValue(measurements),
      appointmentRepositoryProvider.overrideWithValue(
        FakeAppointmentRepository(),
      ),
      appointmentQuestionRepositoryProvider.overrideWithValue(
        FakeAppointmentQuestionRepository(),
      ),
      pregnancyRepositoryProvider.overrideWithValue(
        FakePregnancyRepository(
          active: Pregnancy(
            id: 'p1',
            status: PregnancyStatus.active,
            lmpDate: DateTime(2026, 5, 17),
          ),
        ),
      ),
      profileRepositoryProvider.overrideWithValue(FakeProfileRepository()),
      authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
      currentUserIdProvider.overrideWithValue('u1'),
      clockProvider.overrideWithValue(FixedClock(DateTime(2026, 11, 18, 10))),
      weeklyContentProvider.overrideWith(
        (ref) async => const WeeklyContentFile(
          schemaVersion: 1,
          contentVersion: 'test',
          sources: [],
          weeks: [],
        ),
      ),
      nextAppointmentProvider.overrideWith((ref) async => null),
      checklistProgressProvider.overrideWith(
        (ref) async => (done: 0, total: 30),
      ),
    ],
  );
  await tester.pumpAndSettle();
  return measurements;
}

Future<void> tapPreview(WidgetTester tester) async {
  final button = find.widgetWithText(FilledButton, 'Önizle');
  await tester.ensureVisible(button);
  await tester.tap(button);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Araçlar → "Doktor için rapor" → seçim → önizleme (AC-1, AC-3)', (
    tester,
  ) async {
    final repo = await pumpApp(tester);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Araçlar'),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Doktor için rapor'));
    await tester.tap(find.text('Doktor için rapor'));
    await tester.pumpAndSettle();
    expect(find.text('Rapor oluştur'), findsOneWidget);

    await tapPreview(tester);
    expect(find.text('Rapor önizleme'), findsOneWidget);
    expect(find.text('Yanıbaşı kişisel kayıt özeti'), findsOneWidget);
    expect(repo.lastType, isNull);
    expect(repo.lastFrom, DateTime(2026, 10, 19));
  });

  testWidgets('seçim değişince önizleme farklı seçeneklerle açılır (AC-3)', (
    tester,
  ) async {
    final repo = await pumpApp(tester, location: '/ana-sayfa/rapor');

    // Yalnızca kilo kalsın; aralık gebelik başından beri.
    for (final label in ['Tansiyon', 'Nabız', 'Kan şekeri']) {
      await tester.ensureVisible(find.text(label));
      await tester.tap(find.text(label));
      await tester.pump();
    }
    await tester.tap(find.text('Gebelik başından beri'));
    await tester.pump();
    await tapPreview(tester);

    expect(find.text('Rapor önizleme'), findsOneWidget);
    expect(repo.lastType, MeasurementType.weight);
    expect(repo.lastFrom, DateTime(2026, 5, 17));
  });

  testWidgets('seçenek olmadan önizleme açılırsa seçime dönülür (AC-6)', (
    tester,
  ) async {
    await pumpApp(tester, location: '/ana-sayfa/rapor/onizleme');

    expect(find.text('Rapor oluştur'), findsOneWidget);
    expect(find.text('Rapor önizleme'), findsNothing);
  });
}
