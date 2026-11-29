import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/core/errors/app_failure.dart';
import 'package:yanibasi_app/core/supabase/supabase_providers.dart';
import 'package:yanibasi_app/core/time/clock.dart';
import 'package:yanibasi_app/features/measurements/data/measurement_repository.dart';
import 'package:yanibasi_app/features/measurements/domain/measurement.dart';
import 'package:yanibasi_app/features/measurements/domain/measurement_type.dart';
import 'package:yanibasi_app/features/measurements/presentation/measurement_form_screen.dart';
import 'package:yanibasi_app/features/pregnancy/data/pregnancy_repository.dart';
import 'package:yanibasi_app/features/pregnancy/domain/pregnancy.dart';

import '../../fake/fake_measurement_repository.dart';
import '../../fake/fake_pregnancy_repository.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/finders.dart';

final _now = DateTime(2026, 11, 1, 10);

Measurement weight() => Measurement(
  id: 'm1',
  pregnancyId: 'p1',
  type: MeasurementType.weight,
  measuredAt: DateTime(2026, 10, 31, 8),
  weightKg: 66.5,
);

Finder field(String label) => labeledField(label);

Future<void> pumpForm(
  WidgetTester tester,
  FakeMeasurementRepository repo, {
  String? id,
  VoidCallback? onSaved,
}) async {
  tester.view.physicalSize = const Size(400, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpApp(
    MeasurementFormScreen(id: id, onSaved: onSaved),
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
  await tester.pumpAndSettle();
}

Future<void> save(WidgetTester tester) async {
  await tester.ensureVisible(find.text('Kaydet'));
  await tester.tap(find.text('Kaydet'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('yeni kayıt: aktif gebeliğe create, onSaved çağrılır', (
    tester,
  ) async {
    final repo = FakeMeasurementRepository();
    var saved = 0;
    await pumpForm(tester, repo, onSaved: () => saved++);

    expect(find.text('Ölçüm ekle'), findsOneWidget);
    await tester.enterText(field('Kilo (kg)'), '65,5');
    await save(tester);

    expect(repo.createCalls, 1);
    expect(repo.lastPregnancyId, 'p1');
    expect(repo.lastInput!.type, MeasurementType.weight);
    expect(repo.lastInput!.weightKg, 65.5);
    expect(repo.lastInput!.measuredAt, _now);
    expect(saved, 1);
  });

  testWidgets('DB reddederse kullanıcı mesajı, form kalır', (tester) async {
    final repo = FakeMeasurementRepository()
      ..errorToThrow = const ValidationFailure();
    var saved = 0;
    await pumpForm(tester, repo, onSaved: () => saved++);

    await tester.enterText(field('Kilo (kg)'), '65,5');
    await save(tester);

    expect(find.text(const ValidationFailure().userMessage), findsOneWidget);
    expect(find.text('65,5'), findsOneWidget);
    expect(saved, 0);
  });

  testWidgets('düzenleme: kayıt dolu gelir, update çağrılır', (tester) async {
    final repo = FakeMeasurementRepository(items: [weight()]);
    var saved = 0;
    await pumpForm(tester, repo, id: 'm1', onSaved: () => saved++);

    expect(find.text('Ölçümü düzenle'), findsOneWidget);
    expect(find.text('66,5'), findsOneWidget);
    await tester.enterText(field('Kilo (kg)'), '67');
    await save(tester);

    expect(repo.updateCalls, 1);
    expect(repo.lastId, 'm1');
    expect(repo.items.single.weightKg, 67);
    expect(saved, 1);
  });

  testWidgets('düzenleme: kayıt yoksa "Bu ölçüm bulunamadı."', (tester) async {
    await pumpForm(tester, FakeMeasurementRepository(), id: 'yok');

    expect(find.text('Bu ölçüm bulunamadı.'), findsOneWidget);
    expect(find.text('Kaydet'), findsNothing);
  });

  testWidgets('düzenleme: yükleme hatası Tekrar dene gösterir', (tester) async {
    final repo = FakeMeasurementRepository(items: [weight()])
      ..errorToThrow = const NetworkFailure();
    await pumpForm(tester, repo, id: 'm1');

    expect(find.text(const NetworkFailure().userMessage), findsOneWidget);
    repo.errorToThrow = null;
    await tester.tap(find.text('Tekrar dene'));
    await tester.pumpAndSettle();
    expect(find.text('66,5'), findsOneWidget);
  });
}
