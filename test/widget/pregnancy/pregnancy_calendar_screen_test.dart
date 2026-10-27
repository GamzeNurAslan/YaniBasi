import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/core/errors/app_failure.dart';
import 'package:yanibasi_app/core/supabase/supabase_providers.dart';
import 'package:yanibasi_app/core/time/clock.dart';
import 'package:yanibasi_app/features/pregnancy/data/pregnancy_repository.dart';
import 'package:yanibasi_app/features/pregnancy/domain/pregnancy.dart';
import 'package:yanibasi_app/features/profile/data/profile_repository.dart';

import '../../fake/fake_pregnancy_repository.dart';
import '../../fake/fake_profile_repository.dart';
import '../../helpers/pump_app.dart';

Pregnancy lmp(DateTime d) =>
    Pregnancy(id: 'p1', status: PregnancyStatus.active, lmpDate: d);

Future<void> pumpCalendar(WidgetTester tester, FakePregnancyRepository fake) {
  tester.view.physicalSize = const Size(360, 3000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  return tester.pumpRouterApp(
    initialLocation: '/ana-sayfa/takvim',
    overrides: [
      pregnancyRepositoryProvider.overrideWithValue(fake),
      profileRepositoryProvider.overrideWithValue(FakeProfileRepository()),
      currentUserIdProvider.overrideWithValue('user-a'),
      clockProvider.overrideWithValue(FixedClock(DateTime(2026, 11, 1))),
    ],
  );
}

void main() {
  testWidgets('yükleniyor: gösterge', (tester) async {
    final fake = FakePregnancyRepository()..gate = Completer<void>();
    await pumpCalendar(tester, fake);
    await tester.pump();

    expect(find.text('Gebelik takvimi'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('hata: tekrar dene', (tester) async {
    final fake = FakePregnancyRepository()
      ..errorToThrow = const NetworkFailure();
    await pumpCalendar(tester, fake);
    await tester.pumpAndSettle();

    expect(find.text('Tekrar dene'), findsOneWidget);
  });

  testWidgets('veri: SAT 2026-05-17 → 24. hafta vurgulu, dokununca detay', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final fake = FakePregnancyRepository(active: lmp(DateTime(2026, 5, 17)));
    await pumpCalendar(tester, fake);
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel('24. hafta, Bu hafta'), findsOneWidget);
    await tester.tap(find.text('24'));
    await tester.pumpAndSettle();

    expect(find.text('Haftalık içerik'), findsOneWidget);
    expect(find.text('Gebelik takvimi'), findsNothing);
    handle.dispose();
  });
}
