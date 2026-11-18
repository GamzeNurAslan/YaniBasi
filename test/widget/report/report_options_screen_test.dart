import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/core/supabase/supabase_providers.dart';
import 'package:yanibasi_app/core/time/clock.dart';
import 'package:yanibasi_app/features/measurements/domain/measurement_type.dart';
import 'package:yanibasi_app/features/pregnancy/data/pregnancy_repository.dart';
import 'package:yanibasi_app/features/pregnancy/domain/pregnancy.dart';
import 'package:yanibasi_app/features/report/domain/report_data.dart';
import 'package:yanibasi_app/features/report/presentation/report_options_screen.dart';

import '../../fake/fake_pregnancy_repository.dart';
import '../../helpers/pump_app.dart';

final _now = DateTime(2026, 11, 18, 10);

Future<List<ReportOptions>> pumpOptions(
  WidgetTester tester, {
  Pregnancy? pregnancy,
}) async {
  tester.view.physicalSize = const Size(400, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final previews = <ReportOptions>[];
  await tester.pumpApp(
    ReportOptionsScreen(onPreview: previews.add),
    overrides: [
      pregnancyRepositoryProvider.overrideWithValue(
        FakePregnancyRepository(active: pregnancy),
      ),
      currentUserIdProvider.overrideWithValue('user-a'),
      clockProvider.overrideWithValue(FixedClock(_now)),
    ],
  );
  await tester.pumpAndSettle();
  return previews;
}

Future<void> tapPreview(WidgetTester tester) async {
  final button = find.widgetWithText(FilledButton, 'Önizle');
  await tester.ensureVisible(button);
  await tester.tap(button);
  await tester.pump();
}

void main() {
  testWidgets('varsayılan: son 30 gün (bugün dahil), bütün türler, randevu ve '
      'sorular (AC-2)', (tester) async {
    final previews = await pumpOptions(
      tester,
      pregnancy: Pregnancy(
        id: 'p1',
        status: PregnancyStatus.active,
        lmpDate: DateTime(2026, 5, 17),
      ),
    );

    await tapPreview(tester);

    final o = previews.single;
    expect(o.from, DateTime(2026, 10, 19));
    expect(o.to, DateTime(2026, 11, 18, 23, 59, 59, 999));
    expect(o.types, MeasurementType.values.toSet());
    expect(o.includeAppointments, isTrue);
    expect(o.includeQuestions, isTrue);
  });

  testWidgets('"Gebelik başından beri" gebelik başlangıcını kullanır (AC-2)', (
    tester,
  ) async {
    final previews = await pumpOptions(
      tester,
      pregnancy: Pregnancy(
        id: 'p1',
        status: PregnancyStatus.active,
        lmpDate: DateTime(2026, 5, 17),
      ),
    );

    await tester.tap(find.text('Gebelik başından beri'));
    await tester.pump();
    await tapPreview(tester);

    // SAT'a göre TDT − 280 gün = SAT.
    expect(previews.single.from, DateTime(2026, 5, 17));
  });

  testWidgets('aktif gebelik yoksa "Gebelik başından beri" yok (AC-2)', (
    tester,
  ) async {
    await pumpOptions(tester);
    expect(find.text('Gebelik başından beri'), findsNothing);
    expect(find.text('Son 30 gün'), findsOneWidget);
  });
}
