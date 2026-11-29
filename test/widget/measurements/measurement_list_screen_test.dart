import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/core/errors/app_failure.dart';
import 'package:yanibasi_app/core/supabase/supabase_providers.dart';
import 'package:yanibasi_app/core/time/clock.dart';
import 'package:yanibasi_app/features/measurements/data/measurement_repository.dart';
import 'package:yanibasi_app/features/measurements/domain/measurement.dart';
import 'package:yanibasi_app/features/measurements/domain/measurement_type.dart';
import 'package:yanibasi_app/features/measurements/presentation/measurement_list_screen.dart';
import 'package:yanibasi_app/features/pregnancy/data/pregnancy_repository.dart';
import 'package:yanibasi_app/features/pregnancy/domain/pregnancy.dart';

import '../../fake/fake_measurement_repository.dart';
import '../../fake/fake_pregnancy_repository.dart';
import '../../helpers/pump_app.dart';

final _now = DateTime(2026, 11, 1, 10);

Measurement weight() => Measurement(
  id: 'm1',
  pregnancyId: 'p1',
  type: MeasurementType.weight,
  measuredAt: DateTime(2026, 10, 31, 8),
  weightKg: 66.5,
);

Measurement pressure() => Measurement(
  id: 'm2',
  pregnancyId: 'p1',
  type: MeasurementType.bloodPressure,
  measuredAt: DateTime(2026, 10, 30, 8),
  systolicMmhg: 112,
  diastolicMmhg: 72,
);

Future<void> pumpList(
  WidgetTester tester,
  FakeMeasurementRepository repo, {
  void Function(Measurement)? onEdit,
  VoidCallback? onAdd,
  VoidCallback? onOpenSymptoms,
  bool settle = true,
}) async {
  tester.view.physicalSize = const Size(400, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpApp(
    MeasurementListScreen(
      onAdd: onAdd,
      onEdit: onEdit,
      onOpenSymptoms: onOpenSymptoms,
    ),
    overrides: [
      measurementRepositoryProvider.overrideWithValue(repo),
      pregnancyRepositoryProvider.overrideWithValue(
        FakePregnancyRepository(
          active: Pregnancy(
            id: 'p1',
            status: PregnancyStatus.active,
            lmpDate: DateTime(2026, 5, 17),
          ),
        ),
      ),
      currentUserIdProvider.overrideWithValue('user-a'),
      clockProvider.overrideWithValue(FixedClock(_now)),
    ],
  );
  if (settle) await tester.pumpAndSettle();
}

Future<void> deleteFirst(WidgetTester tester) async {
  await tester.tap(find.byTooltip('İşlemler').first);
  await tester.pumpAndSettle();
  await tester.tap(find.text('Sil').last);
  await tester.pumpAndSettle();
  await tester.tap(find.widgetWithText(FilledButton, 'Sil'));
  await tester.pumpAndSettle();
}

void main() {
  group('tür ön seçimi', turTestleri);
  testWidgets('yüklenirken gösterge görünür', (tester) async {
    final repo = FakeMeasurementRepository()..gate = Completer<void>();
    await pumpList(tester, repo, settle: false);
    await tester.pump();

    expect(find.bySemanticsLabel('Yükleniyor'), findsOneWidget);
    repo.gate!.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('boş: ekleme çağrısı görünür, onAdd çalışır', (tester) async {
    var added = 0;
    await pumpList(tester, FakeMeasurementRepository(), onAdd: () => added++);

    expect(
      find.text(
        'Henüz ölçüm eklemedin. İlk ölçümünü eklemek için + düğmesine dokun.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.byTooltip('Ölçüm ekle'));
    expect(added, 1);
  });

  testWidgets('veri: ölçümler görünür, dokununca onEdit', (tester) async {
    Measurement? edited;
    await pumpList(
      tester,
      FakeMeasurementRepository(items: [weight(), pressure()]),
      onEdit: (m) => edited = m,
    );

    expect(find.text('66,5 kg'), findsOneWidget);
    expect(find.text('112/72 mmHg'), findsOneWidget);
    await tester.tap(find.text('66,5 kg'));
    expect(edited?.id, 'm1');
  });

  testWidgets('hata: kullanıcı mesajı, Tekrar dene yeniden yükler', (
    tester,
  ) async {
    final repo = FakeMeasurementRepository(items: [weight()])
      ..errorToThrow = const NetworkFailure();
    await pumpList(tester, repo);

    expect(find.text(const NetworkFailure().userMessage), findsOneWidget);
    repo.errorToThrow = null;
    await tester.tap(find.text('Tekrar dene'));
    await tester.pumpAndSettle();
    expect(find.text('66,5 kg'), findsOneWidget);
  });

  testWidgets('tür çipi filtreyi repository\'ye iletir', (tester) async {
    final repo = FakeMeasurementRepository(items: [weight(), pressure()]);
    await pumpList(tester, repo);

    // YT7: satırlarda tür adı da yazıyor; çipe ChoiceChip üzerinden dokun.
    await tester.tap(find.widgetWithText(ChoiceChip, 'Tansiyon'));
    await tester.pumpAndSettle();

    expect(repo.lastType, MeasurementType.bloodPressure);
    expect(find.text('66,5 kg'), findsNothing);
    expect(find.text('112/72 mmHg'), findsOneWidget);
  });

  testWidgets('aralık çipi from sınırını değiştirir', (tester) async {
    final repo = FakeMeasurementRepository(items: [weight()]);
    await pumpList(tester, repo);
    expect(repo.lastFrom, DateTime(2026, 10, 3));

    await tester.tap(find.text('Son 7 gün'));
    await tester.pumpAndSettle();
    expect(repo.lastFrom, DateTime(2026, 10, 26));
  });

  testWidgets('silme onaylanınca delete çağrılır, kayıt kalkar', (
    tester,
  ) async {
    final repo = FakeMeasurementRepository(items: [weight()]);
    await pumpList(tester, repo);

    await deleteFirst(tester);

    expect(repo.deleteCalls, 1);
    expect(repo.lastId, 'm1');
    expect(find.text('66,5 kg'), findsNothing);
    expect(
      find.text(
        'Henüz ölçüm eklemedin. İlk ölçümünü eklemek için + düğmesine dokun.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('silme hatasında SnackBar kullanıcı mesajı gösterir', (
    tester,
  ) async {
    final repo = FakeMeasurementRepository(items: [weight()]);
    await pumpList(tester, repo);

    repo.errorToThrow = const UnauthorizedFailure();
    await deleteFirst(tester);

    expect(find.text(const UnauthorizedFailure().userMessage), findsOneWidget);
  });

  testWidgets('"Belirti günlüğü" girişi onOpenSymptoms çağırır (BT3.5 AC-9)', (
    tester,
  ) async {
    var opened = 0;
    await pumpList(
      tester,
      FakeMeasurementRepository(),
      onOpenSymptoms: () => opened++,
    );

    await tester.tap(find.text('Belirti günlüğü'));
    expect(opened, 1);
  });
}

void turTestleri() {
  testWidgets('YT7: seçili tür "Ölçüm ekle" ile forma gider', (tester) async {
    MeasurementType? sent;
    var called = false;
    tester.view.physicalSize = const Size(400, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpApp(
      MeasurementListScreen(
        onAddType: (t) {
          called = true;
          sent = t;
        },
      ),
      overrides: [
        measurementRepositoryProvider.overrideWithValue(
          FakeMeasurementRepository(),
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
        currentUserIdProvider.overrideWithValue('user-a'),
        clockProvider.overrideWithValue(FixedClock(_now)),
      ],
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Ölçüm ekle'));
    expect(called, isTrue);
    expect(sent, isNull);

    await tester.tap(find.text('Tansiyon').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Ölçüm ekle'));
    expect(sent, MeasurementType.bloodPressure);
  });
}
