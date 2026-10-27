import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/app/redirect.dart';
import 'package:yanibasi_app/core/supabase/supabase_providers.dart';
import 'package:yanibasi_app/features/consent/domain/consent_texts.dart';
import 'package:yanibasi_app/features/pregnancy/data/pregnancy_repository.dart';
import 'package:yanibasi_app/features/profile/data/profile_repository.dart';

import '../../fake/fake_pregnancy_repository.dart';
import '../../fake/fake_profile_repository.dart';
import '../../helpers/pump_app.dart';

final onboardingOverrides = [
  pregnancyRepositoryProvider.overrideWithValue(FakePregnancyRepository()),
  profileRepositoryProvider.overrideWithValue(FakeProfileRepository()),
  currentUserIdProvider.overrideWithValue('user-a'),
];

void main() {
  testWidgets('oturumsuz kullanıcı giriş ekranına yönlendirilir', (
    tester,
  ) async {
    await tester.pumpRouterApp(
      initialLocation: '/takip',
      session: SessionStatus.signedOut,
    );

    await tester.pumpAndSettle();

    expect(find.text('Hoş geldin'), findsOneWidget);
    expect(find.text('Takip'), findsNothing);
  });

  testWidgets('oturum açmış kullanıcı girişten ana sayfaya yönlendirilir', (
    tester,
  ) async {
    await tester.pumpRouterApp(
      initialLocation: '/giris',
      session: SessionStatus.signedIn,
    );

    await tester.pumpAndSettle();

    expect(find.text('Ana sayfa'), findsWidgets);
  });

  testWidgets('signedIn iken /giris açılınca ana sayfa görünür', (
    tester,
  ) async {
    await tester.pumpRouterApp(
      initialLocation: '/giris',
      session: SessionStatus.signedIn,
    );

    await tester.pumpAndSettle();

    expect(find.text('Hoş geldin'), findsNothing);
    expect(find.text('Takip'), findsOneWidget);
  });

  testWidgets('loading iken açılış ekranı görünür', (tester) async {
    await tester.pumpRouterApp(session: SessionStatus.loading);
    await tester.pump();

    expect(find.text('Yanıbaşı'), findsOneWidget);
  });

  testWidgets('oturum açılınca ve kapanınca router yönlendirir', (
    tester,
  ) async {
    await tester.pumpRouterApp(
      initialLocation: '/giris',
      session: SessionStatus.signedOut,
    );

    await tester.pumpAndSettle();
    expect(find.text('Hoş geldin'), findsOneWidget);

    tester.setSession(SessionStatus.signedIn);
    await tester.pumpAndSettle();
    expect(find.text('Takip'), findsOneWidget);

    tester.setSession(SessionStatus.signedOut);
    await tester.pumpAndSettle();
    expect(find.text('Hoş geldin'), findsOneWidget);
  });

  testWidgets('rıza yokken ana sayfa yerine rıza ekranı açılır', (
    tester,
  ) async {
    await tester.pumpRouterApp(consent: ConsentGate.missing);
    await tester.pumpAndSettle();

    expect(find.text(consentTitle), findsOneWidget);
    expect(find.text('Takip'), findsNothing);
  });

  testWidgets('rıza geri alınınca rıza ekranına, verilince ana sayfaya', (
    tester,
  ) async {
    await tester.pumpRouterApp();
    await tester.pumpAndSettle();

    expect(find.text('Takip'), findsOneWidget);

    tester.setConsent(ConsentGate.missing);
    await tester.pumpAndSettle();
    expect(find.text(consentTitle), findsOneWidget);

    tester.setConsent(ConsentGate.given);
    await tester.pumpAndSettle();
    expect(find.text('Takip'), findsOneWidget);
  });

  testWidgets('aktif gebelik yokken başlangıç ekranı açılır', (tester) async {
    await tester.pumpRouterApp(
      pregnancy: PregnancyGate.none,
      overrides: onboardingOverrides,
    );
    await tester.pumpAndSettle();

    expect(find.text('Hoş geldin, birlikte başlayalım'), findsOneWidget);
    expect(find.text('Takip'), findsNothing);
  });

  testWidgets('gebelik oluşunca ana sayfaya, bitince başlangıca gider', (
    tester,
  ) async {
    await tester.pumpRouterApp(
      pregnancy: PregnancyGate.none,
      overrides: onboardingOverrides,
    );
    await tester.pumpAndSettle();
    expect(find.text('Hoş geldin, birlikte başlayalım'), findsOneWidget);

    tester.setPregnancy(PregnancyGate.active);
    await tester.pumpAndSettle();
    expect(find.text('Takip'), findsOneWidget);
    expect(find.text('Hoş geldin, birlikte başlayalım'), findsNothing);

    tester.setPregnancy(PregnancyGate.none);
    await tester.pumpAndSettle();
    expect(find.text('Hoş geldin, birlikte başlayalım'), findsOneWidget);
  });

  testWidgets('gebelik yüklenirken açılış ekranı görünür', (tester) async {
    await tester.pumpRouterApp(pregnancy: PregnancyGate.loading);
    await tester.pump();

    expect(find.text('Yanıbaşı'), findsOneWidget);
    expect(find.text('Takip'), findsNothing);
  });
}
