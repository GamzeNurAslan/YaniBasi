import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/core/errors/app_failure.dart';
import 'package:yanibasi_app/core/supabase/supabase_providers.dart';
import 'package:yanibasi_app/core/time/clock.dart';
import 'package:yanibasi_app/features/appointments/data/appointment_question_repository.dart';
import 'package:yanibasi_app/features/appointments/data/appointment_repository.dart';
import 'package:yanibasi_app/features/measurements/data/measurement_repository.dart';
import 'package:yanibasi_app/features/measurements/domain/measurement.dart';
import 'package:yanibasi_app/features/measurements/domain/measurement_type.dart';
import 'package:yanibasi_app/features/pregnancy/data/pregnancy_repository.dart';
import 'package:yanibasi_app/features/pregnancy/domain/pregnancy.dart';
import 'package:yanibasi_app/features/profile/data/profile_repository.dart';
import 'package:yanibasi_app/features/report/domain/report_data.dart';
import 'package:yanibasi_app/features/report/presentation/report_preview_screen.dart';

import '../../fake/fake_appointment_question_repository.dart';
import '../../fake/fake_appointment_repository.dart';
import '../../fake/fake_measurement_repository.dart';
import '../../fake/fake_pregnancy_repository.dart';
import '../../fake/fake_profile_repository.dart';
import '../../helpers/pump_app.dart';

final _options = ReportOptions(
  from: DateTime(2026, 11, 1),
  to: DateTime(2026, 11, 18, 23, 59, 59, 999),
  types: MeasurementType.values.toSet(),
  includeAppointments: true,
  includeQuestions: true,
);

Future<void> pumpPreview(
  WidgetTester tester,
  FakeMeasurementRepository measurements, {
  bool settle = true,
}) async {
  tester.view.physicalSize = const Size(400, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpApp(
    ReportPreviewScreen(options: _options),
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
      currentUserIdProvider.overrideWithValue('user-a'),
      clockProvider.overrideWithValue(FixedClock(DateTime(2026, 11, 18, 10))),
    ],
  );
  if (settle) await tester.pumpAndSettle();
}

FilledButton shareButton(WidgetTester tester) =>
    tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Paylaş'));

void main() {
  testWidgets('yükleniyor: "Rapor hazırlanıyor." (AC-4)', (tester) async {
    final repo = FakeMeasurementRepository()..gate = Completer<void>();
    await pumpPreview(tester, repo, settle: false);
    await tester.pump();

    expect(find.text('Rapor hazırlanıyor.'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    repo.gate!.complete();
    await tester.pumpAndSettle();
    expect(find.text('Rapor hazırlanıyor.'), findsNothing);
  });

  testWidgets('hata: mesaj ve "Tekrar dene" yeniden okur (AC-4)', (
    tester,
  ) async {
    final repo = FakeMeasurementRepository()
      ..errorToThrow = const NetworkFailure();
    await pumpPreview(tester, repo);

    expect(find.text(const NetworkFailure().userMessage), findsOneWidget);

    repo.errorToThrow = null;
    await tester.tap(find.text('Tekrar dene'));
    await tester.pumpAndSettle();
    expect(find.text('Bu aralıkta kayıt yok.'), findsOneWidget);
  });

  testWidgets('boş aralık: "Bu aralıkta kayıt yok.", Paylaş kapalı (AC-5)', (
    tester,
  ) async {
    await pumpPreview(tester, FakeMeasurementRepository());

    expect(find.text('Bu aralıkta kayıt yok.'), findsOneWidget);
    expect(shareButton(tester).onPressed, isNull);
  });

  testWidgets('veri: rapor görünür; GC5.2 bağlanana kadar Paylaş kapalı '
      '(AC-4, AC-7)', (tester) async {
    await pumpPreview(
      tester,
      FakeMeasurementRepository(
        items: [
          Measurement(
            id: 'm1',
            pregnancyId: 'p1',
            type: MeasurementType.weight,
            measuredAt: DateTime(2026, 11, 10, 8),
            weightKg: 65,
          ),
        ],
      ),
    );

    expect(find.text('Yanıbaşı kişisel kayıt özeti'), findsOneWidget);
    expect(find.text('Ölçümler'), findsOneWidget);
    expect(shareButton(tester).onPressed, isNull);
  });
}
