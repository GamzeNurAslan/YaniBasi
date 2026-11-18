// GC6.1: kaydedilmemiş formdan geri tuşu, router üzerinden.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/core/supabase/supabase_providers.dart';
import 'package:yanibasi_app/core/time/clock.dart';
import 'package:yanibasi_app/features/auth/data/auth_repository.dart';
import 'package:yanibasi_app/features/measurements/data/measurement_repository.dart';
import 'package:yanibasi_app/features/pregnancy/data/pregnancy_repository.dart';
import 'package:yanibasi_app/features/pregnancy/domain/pregnancy.dart';
import 'package:yanibasi_app/features/profile/data/profile_repository.dart';

import '../../fake/fake_auth_repository.dart';
import '../../fake/fake_measurement_repository.dart';
import '../../fake/fake_pregnancy_repository.dart';
import '../../fake/fake_profile_repository.dart';
import '../../helpers/pump_app.dart';

Future<FakeMeasurementRepository> pumpTakip(WidgetTester tester) async {
  tester.view.physicalSize = const Size(400, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final repo = FakeMeasurementRepository();
  await tester.pumpRouterApp(
    initialLocation: '/takip',
    overrides: [
      measurementRepositoryProvider.overrideWithValue(repo),
      profileRepositoryProvider.overrideWithValue(FakeProfileRepository()),
      authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
      pregnancyRepositoryProvider.overrideWithValue(
        FakePregnancyRepository(
          active: Pregnancy(
            id: 'p1',
            status: PregnancyStatus.active,
            lmpDate: DateTime(2026, 5, 17),
          ),
        ),
      ),
      currentUserIdProvider.overrideWithValue('u1'),
      clockProvider.overrideWithValue(FixedClock(DateTime(2026, 11, 18, 10))),
    ],
  );
  await tester.pumpAndSettle();
  await tester.tap(find.byTooltip('Ölçüm ekle'));
  await tester.pumpAndSettle();
  return repo;
}

Future<void> back(WidgetTester tester) async {
  await tester.tap(find.byType(BackButton));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('dokunulmamış form: geri tuşu soru sormadan listeye döner', (
    tester,
  ) async {
    await pumpTakip(tester);
    await back(tester);

    expect(find.text('Değişiklikler kaydedilmesin mi?'), findsNothing);
    expect(find.text('Belirti günlüğü'), findsOneWidget);
  });

  testWidgets('yazılmış form: onay; Vazgeç formda bırakır, değer korunur', (
    tester,
  ) async {
    final repo = await pumpTakip(tester);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Kilo (kg)'),
      '65,5',
    );
    await tester.pump();

    await back(tester);
    expect(find.text('Değişiklikler kaydedilmesin mi?'), findsOneWidget);
    await tester.tap(find.text('Vazgeç'));
    await tester.pumpAndSettle();
    expect(find.text('65,5'), findsOneWidget);

    await back(tester);
    await tester.tap(find.text('Kaydetmeden çık'));
    await tester.pumpAndSettle();
    expect(find.text('Belirti günlüğü'), findsOneWidget);
    expect(repo.createCalls, 0);
  });

  testWidgets('kaydedince soru sorulmadan listeye dönülür', (tester) async {
    final repo = await pumpTakip(tester);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Kilo (kg)'),
      '65,5',
    );
    await tester.ensureVisible(find.text('Kaydet'));
    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle();

    expect(repo.createCalls, 1);
    expect(find.text('Değişiklikler kaydedilmesin mi?'), findsNothing);
    expect(find.text('65,5 kg'), findsOneWidget);
  });
}
