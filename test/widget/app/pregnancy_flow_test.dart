import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/core/errors/app_failure.dart';
import 'package:yanibasi_app/core/supabase/supabase_providers.dart';
import 'package:yanibasi_app/core/time/clock.dart';
import 'package:yanibasi_app/features/auth/data/auth_repository.dart';
import 'package:yanibasi_app/features/content/data/weekly_content_source.dart';
import 'package:yanibasi_app/features/content/domain/weekly_content.dart';
import 'package:yanibasi_app/features/pregnancy/data/pregnancy_repository.dart';
import 'package:yanibasi_app/features/pregnancy/domain/pregnancy.dart';
import 'package:yanibasi_app/features/profile/data/profile_repository.dart';
import 'package:yanibasi_app/features/profile/domain/profile.dart';

import '../../fake/fake_auth_repository.dart';
import '../../fake/fake_pregnancy_repository.dart';
import '../../fake/fake_profile_repository.dart';
import '../../helpers/pump_app.dart';

Future<void> pumpFlow(
  WidgetTester tester,
  FakePregnancyRepository pregnancies,
) async {
  tester.view.physicalSize = const Size(400, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpRouterApp(
    realPregnancyGate: true,
    overrides: [
      pregnancyRepositoryProvider.overrideWithValue(pregnancies),
      profileRepositoryProvider.overrideWithValue(
        FakeProfileRepository(
          profile: const Profile(id: 'user-a', displayName: 'Ayşe'),
        ),
      ),
      authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
      currentUserIdProvider.overrideWithValue('user-a'),
      clockProvider.overrideWithValue(FixedClock(DateTime(2026, 11, 1))),
      weeklyContentProvider.overrideWith(
        (ref) async => const WeeklyContentFile(
          schemaVersion: 1,
          contentVersion: 'test',
          sources: [],
          weeks: [],
        ),
      ),
    ],
  );
  await tester.pumpAndSettle();
}

FakePregnancyRepository existing() => FakePregnancyRepository(
  active: Pregnancy(
    id: 'p1',
    status: PregnancyStatus.active,
    lmpDate: DateTime(2026, 5, 17),
  ),
);

/// Açılışta gebelik yüklenirken konum `/acilis`'a düştüğü için profil ve
/// düzenleme ekranına ana sayfadan gidilir.
Future<void> openEdit(WidgetTester tester) async {
  await tester.tap(find.text('Profil'));
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.text('Gebelik bilgilerini düzenle'));
  await tester.tap(find.text('Gebelik bilgilerini düzenle'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'gebelik yokken başlangıç formu açılır; kayıt sonrası ana sayfada '
    'hesaplanan hafta görünür',
    (tester) async {
      final fake = FakePregnancyRepository();
      await pumpFlow(tester, fake);

      expect(find.text('Hoş geldin, birlikte başlayalım'), findsOneWidget);

      await tester.tap(find.text('Son adet tarihi'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tamam'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Başla'));
      await tester.pumpAndSettle();

      expect(fake.createCalls, 1);
      expect(find.text('Hoş geldin, birlikte başlayalım'), findsNothing);
      expect(find.text('Merhaba, Ayşe'), findsOneWidget);
      expect(find.text('0 hafta 0 gün'), findsOneWidget);
    },
  );

  testWidgets('gönderim sürerken ve hatada form açık kalır', (tester) async {
    // Hata yalnızca gönderimde: ilk yükleme hatası açılışta kalır (#178).
    final fake = FakePregnancyRepository();
    await pumpFlow(tester, fake);
    fake.errorToThrow = const NetworkFailure();

    await tester.tap(find.text('Son adet tarihi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tamam'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Başla'));
    await tester.pumpAndSettle();

    expect(find.text('Hoş geldin, birlikte başlayalım'), findsOneWidget);
    expect(find.text(const NetworkFailure().userMessage), findsOneWidget);
    expect(find.text('1 Kasım 2026'), findsOneWidget);
  });

  testWidgets('profilden gebelik düzenlemeye gidilir, kaydedince profile '
      'dönülür', (tester) async {
    final fake = existing();
    await pumpFlow(tester, fake);

    await openEdit(tester);
    expect(find.text('17 Mayıs 2026'), findsOneWidget);

    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle();

    expect(fake.updateCalls, 1);
    expect(find.text('Gebelik bilgilerini düzenle'), findsOneWidget);
    expect(find.text('Kaydet'), findsNothing);
  });

  testWidgets('düzenleme hatasında aynı ekranda kalınır', (tester) async {
    final fake = existing();
    await pumpFlow(tester, fake);
    await openEdit(tester);

    fake.errorToThrow = const NetworkFailure();
    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle();

    expect(find.text(const NetworkFailure().userMessage), findsOneWidget);
    expect(find.text('Hoş geldin, birlikte başlayalım'), findsNothing);
    expect(find.text('Kaydet'), findsOneWidget);
  });

  testWidgets('takibi sonlandırınca başlangıç formuna dönülür', (tester) async {
    final fake = existing();
    await pumpFlow(tester, fake);
    await openEdit(tester);

    await tester.tap(find.text('Gebelik takibini sonlandır'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Takibi sonlandır'));
    await tester.pumpAndSettle();

    expect(fake.endCalls, 1);
    expect(find.text('Hoş geldin, birlikte başlayalım'), findsOneWidget);
  });
}
