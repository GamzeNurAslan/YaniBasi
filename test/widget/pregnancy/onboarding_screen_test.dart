import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/core/errors/app_failure.dart';
import 'package:yanibasi_app/core/supabase/supabase_providers.dart';
import 'package:yanibasi_app/core/time/clock.dart';
import 'package:yanibasi_app/features/pregnancy/data/pregnancy_repository.dart';
import 'package:yanibasi_app/features/pregnancy/domain/pregnancy.dart';
import 'package:yanibasi_app/features/pregnancy/presentation/onboarding_screen.dart';
import 'package:yanibasi_app/features/profile/data/profile_repository.dart';
import 'package:yanibasi_app/features/profile/domain/profile.dart';

import '../../fake/fake_pregnancy_repository.dart';
import '../../fake/fake_profile_repository.dart';
import '../../helpers/pump_app.dart';

final _today = DateTime(2026, 11, 1);

Future<void> pumpOnboarding(
  WidgetTester tester,
  FakePregnancyRepository pregnancies,
  FakeProfileRepository profiles,
) {
  tester.view.physicalSize = const Size(400, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  return tester.pumpApp(
    const OnboardingScreen(),
    overrides: [
      pregnancyRepositoryProvider.overrideWithValue(pregnancies),
      profileRepositoryProvider.overrideWithValue(profiles),
      currentUserIdProvider.overrideWithValue('user-a'),
      clockProvider.overrideWithValue(FixedClock(_today)),
    ],
  );
}

/// Tarih seçiciyi açar ve başlangıç günü (bugün) ile onaylar.
Future<void> pickToday(WidgetTester tester) async {
  await tester.tap(find.text('Son adet tarihi'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Tamam'));
  await tester.pumpAndSettle();
}

Future<void> submit(WidgetTester tester) async {
  await tester.tap(find.text('Başla'));
  await tester.pumpAndSettle();
}

FakeProfileRepository profileNamed(String? name) => FakeProfileRepository(
  profile: Profile(id: 'user-a', displayName: name),
);

void main() {
  testWidgets('kaydetme fake repository\'ye doğru tarihi iletir', (
    tester,
  ) async {
    final pregnancies = FakePregnancyRepository();
    final profiles = profileNamed(null);
    await pumpOnboarding(tester, pregnancies, profiles);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField), 'Ayşe');
    await pickToday(tester);
    await submit(tester);

    expect(pregnancies.createCalls, 1);
    expect(pregnancies.lastLmpDate, DateTime(2026, 11, 1));
    expect(pregnancies.lastDoctorDueDate, isNull);
    expect(profiles.updateNameCalls, 1);
    expect(profiles.lastName, 'Ayşe');
  });

  testWidgets('ad değişmediyse profil güncellenmez', (tester) async {
    final pregnancies = FakePregnancyRepository();
    final profiles = profileNamed('Ayşe');
    await pumpOnboarding(tester, pregnancies, profiles);
    await tester.pumpAndSettle();

    expect(find.text('Ayşe'), findsOneWidget);
    await pickToday(tester);
    await submit(tester);

    expect(profiles.updateNameCalls, 0);
    expect(pregnancies.createCalls, 1);
  });

  testWidgets('çakışma hatasında mesaj formun üstünde görünür', (tester) async {
    final pregnancies = FakePregnancyRepository(
      active: Pregnancy(
        id: 'p1',
        status: PregnancyStatus.active,
        lmpDate: DateTime(2026, 5, 17),
      ),
    );
    await pumpOnboarding(tester, pregnancies, profileNamed('Ayşe'));
    await tester.pumpAndSettle();

    await pickToday(tester);
    await submit(tester);

    expect(find.text('Zaten aktif bir gebelik kaydın var.'), findsOneWidget);
    expect(find.text('Başla'), findsOneWidget);
    expect(find.text('Ayşe'), findsOneWidget);
  });

  testWidgets('ağ hatasında kullanıcı mesajı görünür, ham hata görünmez', (
    tester,
  ) async {
    final pregnancies = FakePregnancyRepository();
    await pumpOnboarding(tester, pregnancies, profileNamed('Ayşe'));
    await tester.pumpAndSettle();

    pregnancies.errorToThrow = const NetworkFailure();
    await pickToday(tester);
    await submit(tester);

    expect(find.text(const NetworkFailure().userMessage), findsOneWidget);
    expect(find.textContaining('Exception'), findsNothing);
  });

  testWidgets('gönderim sürerken düğme gösterge ile devre dışıdır', (
    tester,
  ) async {
    final pregnancies = FakePregnancyRepository();
    await pumpOnboarding(tester, pregnancies, profileNamed('Ayşe'));
    await tester.pumpAndSettle();

    pregnancies.gate = Completer<void>();
    await pickToday(tester);
    await tester.tap(find.text('Başla'));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsWidgets);
    pregnancies.gate!.complete();
    await tester.pumpAndSettle();
    expect(pregnancies.createCalls, 1);
  });

  testWidgets('geçersiz form gönderilmez', (tester) async {
    final pregnancies = FakePregnancyRepository();
    await pumpOnboarding(tester, pregnancies, profileNamed(null));
    await tester.pumpAndSettle();

    await submit(tester);

    expect(find.text('Adını yaz.'), findsOneWidget);
    expect(pregnancies.createCalls, 0);
  });
}
