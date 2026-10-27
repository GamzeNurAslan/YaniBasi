import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/core/errors/app_failure.dart';
import 'package:yanibasi_app/core/supabase/supabase_providers.dart';
import 'package:yanibasi_app/core/time/clock.dart';
import 'package:yanibasi_app/features/home/presentation/home_screen.dart';
import 'package:yanibasi_app/features/pregnancy/data/pregnancy_repository.dart';
import 'package:yanibasi_app/features/pregnancy/domain/pregnancy.dart';
import 'package:yanibasi_app/features/profile/data/profile_repository.dart';
import 'package:yanibasi_app/features/profile/domain/profile.dart';

import '../../fake/fake_pregnancy_repository.dart';
import '../../fake/fake_profile_repository.dart';
import '../../helpers/pump_app.dart';

Future<void> pumpHome(
  WidgetTester tester,
  FakePregnancyRepository fake, {
  FakeProfileRepository? profiles,
}) {
  return tester.pumpApp(
    const Scaffold(body: HomeScreen()),
    overrides: [
      pregnancyRepositoryProvider.overrideWithValue(fake),
      profileRepositoryProvider.overrideWithValue(
        profiles ?? FakeProfileRepository(),
      ),
      currentUserIdProvider.overrideWithValue('user-a'),
      clockProvider.overrideWithValue(FixedClock(DateTime(2026, 11, 1))),
    ],
  );
}

Pregnancy lmp(DateTime d) =>
    Pregnancy(id: 'p1', status: PregnancyStatus.active, lmpDate: d);

void main() {
  testWidgets('yükleniyor durumunda gösterge görünür', (tester) async {
    final fake = FakePregnancyRepository()..gate = Completer<void>();
    await pumpHome(tester, fake);
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.textContaining('hafta'), findsNothing);
  });

  testWidgets('hata durumunda tekrar dene görünür ve çalışır', (tester) async {
    final fake = FakePregnancyRepository()
      ..errorToThrow = const NetworkFailure();
    await pumpHome(tester, fake);
    await tester.pumpAndSettle();

    expect(find.text('Tekrar dene'), findsOneWidget);

    fake
      ..errorToThrow = null
      ..active = lmp(DateTime(2026, 5, 17));
    await tester.tap(find.text('Tekrar dene'));
    await tester.pumpAndSettle();

    expect(find.textContaining('24 hafta'), findsOneWidget);
  });

  testWidgets('veri: SAT 2026-05-17 → 24 hafta 0 gün, 2. trimester', (
    tester,
  ) async {
    final fake = FakePregnancyRepository(active: lmp(DateTime(2026, 5, 17)));
    await pumpHome(
      tester,
      fake,
      profiles: FakeProfileRepository(
        profile: const Profile(id: 'user-a', displayName: 'Ayşe'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('24 hafta 0 gün'), findsOneWidget);
    expect(find.text('2. trimester'), findsOneWidget);
    expect(find.text('Bu haftayı oku'), findsOneWidget);
    expect(find.text('Takvim'), findsOneWidget);
    expect(find.text('Merhaba, Ayşe'), findsOneWidget);
  });

  testWidgets('değer tarihten hesaplanır: başka SAT başka hafta', (
    tester,
  ) async {
    final fake = FakePregnancyRepository(active: lmp(DateTime(2026, 8, 2)));
    await pumpHome(tester, fake);
    await tester.pumpAndSettle();

    expect(find.text('13 hafta 0 gün'), findsOneWidget);
    expect(find.text('1. trimester'), findsOneWidget);
    expect(find.text('24 hafta 0 gün'), findsNothing);
  });
}
