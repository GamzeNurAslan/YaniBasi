import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/core/supabase/supabase_providers.dart';
import 'package:yanibasi_app/core/time/clock.dart';
import 'package:yanibasi_app/features/auth/data/auth_repository.dart';
import 'package:yanibasi_app/features/measurements/data/measurement_repository.dart';
import 'package:yanibasi_app/features/measurements/domain/measurement.dart';
import 'package:yanibasi_app/features/measurements/domain/measurement_type.dart';
import 'package:yanibasi_app/features/pregnancy/data/pregnancy_repository.dart';
import 'package:yanibasi_app/features/pregnancy/domain/pregnancy.dart';
import 'package:yanibasi_app/features/profile/data/profile_repository.dart';

import '../../fake/fake_auth_repository.dart';
import '../../fake/fake_measurement_repository.dart';
import '../../fake/fake_pregnancy_repository.dart';
import '../../fake/fake_profile_repository.dart';
import '../../helpers/pump_app.dart';

Future<void> pumpTakip(
  WidgetTester tester,
  FakeMeasurementRepository repo, {
  String location = '/takip',
}) async {
  tester.view.physicalSize = const Size(400, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpRouterApp(
    initialLocation: location,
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
      clockProvider.overrideWithValue(FixedClock(DateTime(2026, 11, 1, 10))),
    ],
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('/takip → ekle → kaydet → listede görünür', (tester) async {
    final repo = FakeMeasurementRepository();
    await pumpTakip(tester, repo);

    await tester.tap(find.byTooltip('Ölçüm ekle'));
    await tester.pumpAndSettle();
    expect(find.text('Ölçüm ekle'), findsWidgets);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Kilo (kg)'),
      '65,5',
    );
    await tester.ensureVisible(find.text('Kaydet'));
    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle();

    expect(repo.createCalls, 1);
    expect(find.text('65,5 kg'), findsOneWidget);
    expect(find.text('Kaydet'), findsNothing);
  });

  testWidgets('/takip/:id dolu form açar', (tester) async {
    final repo = FakeMeasurementRepository(
      items: [
        Measurement(
          id: 'm1',
          pregnancyId: 'p1',
          type: MeasurementType.weight,
          measuredAt: DateTime(2026, 10, 31, 8),
          weightKg: 66.5,
        ),
      ],
    );
    await pumpTakip(tester, repo, location: '/takip/m1');

    expect(find.text('Ölçümü düzenle'), findsOneWidget);
    expect(find.text('66,5'), findsOneWidget);
  });
}
