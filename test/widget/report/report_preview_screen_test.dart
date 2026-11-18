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
import 'package:yanibasi_app/features/report/data/report_share.dart';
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
  ReportSharer? sharer,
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
      if (sharer != null) reportSharerProvider.overrideWithValue(sharer),
      currentUserIdProvider.overrideWithValue('user-a'),
      clockProvider.overrideWithValue(FixedClock(DateTime(2026, 11, 18, 10))),
    ],
  );
  if (settle) await tester.pumpAndSettle();
}

final _weight = Measurement(
  id: 'm1',
  pregnancyId: 'p1',
  type: MeasurementType.weight,
  measuredAt: DateTime(2026, 11, 10, 8),
  weightKg: 65,
);

Finder get pageShareButton => find.widgetWithText(FilledButton, 'Paylaş');

Future<void> confirmShare(WidgetTester tester) async {
  await tester.tap(pageShareButton);
  await tester.pumpAndSettle();
  await tester.tap(
    find.descendant(
      of: find.byType(AlertDialog),
      matching: find.text('Paylaş'),
    ),
  );
  await tester.pumpAndSettle();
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

  testWidgets('veri: rapor görünür; Paylaş açık, basınca paylaşır (AC-3)', (
    tester,
  ) async {
    final shared = <ReportData>[];
    await pumpPreview(
      tester,
      FakeMeasurementRepository(items: [_weight]),
      sharer: (data, {required now}) async => shared.add(data),
    );

    expect(find.text('Yanıbaşı kişisel kayıt özeti'), findsOneWidget);
    expect(find.text('Ölçümler'), findsOneWidget);
    expect(shareButton(tester).onPressed, isNotNull);
    expect(shared, isEmpty);

    await confirmShare(tester);

    expect(shared, hasLength(1));
  });

  testWidgets('paylaşmadan önce bilgilendirme; Vazgeç paylaşmaz (AC-1)', (
    tester,
  ) async {
    final shared = <ReportData>[];
    await pumpPreview(
      tester,
      FakeMeasurementRepository(items: [_weight]),
      sharer: (data, {required now}) async => shared.add(data),
    );

    await tester.tap(pageShareButton);
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsOneWidget);
    expect(
      find.textContaining('Rapor sağlık bilgilerini içerir.'),
      findsOneWidget,
    );
    expect(shared, isEmpty);

    await tester.tap(find.text('Vazgeç'));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing);
    expect(shared, isEmpty);
  });

  testWidgets('üretim sürerken buton yükleniyor (AC-5)', (tester) async {
    final gate = Completer<void>();
    await pumpPreview(
      tester,
      FakeMeasurementRepository(items: [_weight]),
      sharer: (data, {required now}) => gate.future,
    );

    await tester.tap(pageShareButton);
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Paylaş'),
      ),
    );
    await tester.pump();
    // Diyalog kapanış animasyonu bitsin (spinner sonsuz döndüğünden settle yok).
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Paylaş'), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );

    gate.complete();
    await tester.pumpAndSettle();
    expect(shareButton(tester).onPressed, isNotNull);
  });

  testWidgets('paylaşım hata verirse genel mesaj, ayrıntı yok (AC-5, AC-S1)', (
    tester,
  ) async {
    await pumpPreview(
      tester,
      FakeMeasurementRepository(items: [_weight]),
      sharer: (data, {required now}) async => throw StateError('gizli ayrıntı'),
    );

    await confirmShare(tester);

    expect(find.text('Rapor paylaşılamadı. Tekrar dene.'), findsOneWidget);
    expect(find.textContaining('gizli ayrıntı'), findsNothing);
    expect(shareButton(tester).onPressed, isNotNull);
  });
}
