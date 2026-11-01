import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/core/errors/app_failure.dart';
import 'package:yanibasi_app/core/supabase/supabase_providers.dart';
import 'package:yanibasi_app/core/time/clock.dart';
import 'package:yanibasi_app/features/content/domain/disclaimers.dart';
import 'package:yanibasi_app/features/pregnancy/data/pregnancy_repository.dart';
import 'package:yanibasi_app/features/pregnancy/domain/pregnancy.dart';
import 'package:yanibasi_app/features/symptoms/data/symptom_repository.dart';
import 'package:yanibasi_app/features/symptoms/domain/symptom_type.dart';
import 'package:yanibasi_app/features/symptoms/presentation/symptom_form_screen.dart';

import '../../fake/fake_pregnancy_repository.dart';
import '../../fake/fake_symptom_repository.dart';
import '../../helpers/pump_app.dart';

final _now = DateTime(2026, 11, 1, 10);

Future<void> pumpForm(
  WidgetTester tester,
  FakeSymptomRepository repo, {
  VoidCallback? onSaved,
}) async {
  tester.view.physicalSize = const Size(400, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpApp(
    SymptomFormScreen(onSaved: onSaved),
    overrides: [
      symptomRepositoryProvider.overrideWithValue(repo),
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
}

Future<void> fillAndSave(WidgetTester tester) async {
  await tester.tap(find.widgetWithText(ChoiceChip, 'Bulantı'));
  await tester.tap(find.widgetWithText(ChoiceChip, '3'));
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.text('Kaydet'));
  await tester.tap(find.text('Kaydet'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('kaydet: aktif gebeliğe create, onSaved; uyarı görünür (AC-8)', (
    tester,
  ) async {
    final repo = FakeSymptomRepository();
    var saved = 0;
    await pumpForm(tester, repo, onSaved: () => saved++);

    expect(find.text('Belirti ekle'), findsOneWidget);
    expect(find.text(Disclaimers.symptoms), findsOneWidget);
    await fillAndSave(tester);

    expect(repo.createCalls, 1);
    expect(repo.lastPregnancyId, 'p1');
    expect(repo.lastInput!.symptom, SymptomType.nausea);
    expect(repo.lastInput!.severity, 3);
    expect(repo.lastInput!.loggedAt, _now);
    expect(saved, 1);
  });

  testWidgets('seçim yoksa istek gitmez', (tester) async {
    final repo = FakeSymptomRepository();
    await pumpForm(tester, repo);

    await tester.ensureVisible(find.text('Kaydet'));
    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle();

    expect(repo.createCalls, 0);
    expect(find.text('Bir belirti seç.'), findsOneWidget);
  });

  testWidgets('DB reddederse kullanıcı mesajı, form kalır (AC-8)', (
    tester,
  ) async {
    final repo = FakeSymptomRepository()
      ..errorToThrow = const ValidationFailure();
    var saved = 0;
    await pumpForm(tester, repo, onSaved: () => saved++);

    await fillAndSave(tester);

    expect(find.text(const ValidationFailure().userMessage), findsOneWidget);
    expect(find.text('Kaydet'), findsOneWidget);
    expect(saved, 0);
  });
}
