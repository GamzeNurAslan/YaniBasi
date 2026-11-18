import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/core/supabase/supabase_providers.dart';
import 'package:yanibasi_app/core/time/clock.dart';
import 'package:yanibasi_app/features/auth/data/auth_repository.dart';
import 'package:yanibasi_app/features/measurements/data/measurement_repository.dart';
import 'package:yanibasi_app/features/pregnancy/data/pregnancy_repository.dart';
import 'package:yanibasi_app/features/pregnancy/domain/pregnancy.dart';
import 'package:yanibasi_app/features/profile/data/profile_repository.dart';
import 'package:yanibasi_app/features/symptoms/data/symptom_repository.dart';

import '../../fake/fake_auth_repository.dart';
import '../../fake/fake_measurement_repository.dart';
import '../../fake/fake_pregnancy_repository.dart';
import '../../fake/fake_profile_repository.dart';
import '../../fake/fake_symptom_repository.dart';
import '../../helpers/pump_app.dart';

void main() {
  testWidgets('/takip → Belirti günlüğü → ekle → kaydet → listede (AC-9)', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final symptoms = FakeSymptomRepository();
    await tester.pumpRouterApp(
      initialLocation: '/takip',
      overrides: [
        measurementRepositoryProvider.overrideWithValue(
          FakeMeasurementRepository(),
        ),
        symptomRepositoryProvider.overrideWithValue(symptoms),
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

    // `belirti` rotası `:id` olarak (ölçüm formu) eşleşmemeli.
    await tester.tap(find.text('Belirti günlüğü'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Henüz belirti kaydı eklemedin. Eklemek için + düğmesine dokun.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.byTooltip('Belirti ekle'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, 'Yorgunluk'));
    await tester.tap(find.widgetWithText(ChoiceChip, '2'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Kaydet'));
    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle();

    expect(symptoms.createCalls, 1);
    expect(find.text('Yorgunluk'), findsOneWidget);
    expect(find.text('Belirti günlüğü'), findsOneWidget);
    expect(find.text('Kaydet'), findsNothing);
  });
}
