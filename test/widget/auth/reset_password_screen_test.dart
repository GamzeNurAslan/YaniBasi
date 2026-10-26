import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/core/errors/app_failure.dart';
import 'package:yanibasi_app/core/supabase/supabase_providers.dart';
import 'package:yanibasi_app/features/auth/data/auth_repository.dart';

import '../../fake/fake_auth_repository.dart';
import '../../helpers/pump_app.dart';

void main() {
  testWidgets('iki adım: kod gönder, kodla şifre güncelle, ana sayfa', (
    tester,
  ) async {
    final repo = FakeAuthRepository();
    await tester.pumpRouterApp(
      initialLocation: '/sifre-sifirla',
      session: SessionStatus.signedOut,
      overrides: [authRepositoryProvider.overrideWithValue(repo)],
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.bySemanticsLabel('E-posta'), 'a@test.com');
    await tester.tap(find.text('Kod gönder'));
    await tester.pumpAndSettle();
    expect(repo.sendCodeCalls, 1);
    expect(find.text('Şifremi güncelle'), findsOneWidget);

    await tester.enterText(find.bySemanticsLabel('Kod'), '123456');
    await tester.enterText(
      find.bySemanticsLabel('Yeni şifre').first,
      'yenisifre1',
    );
    await tester.enterText(
      find.bySemanticsLabel('Yeni şifre tekrar'),
      'yenisifre1',
    );
    await tester.tap(find.text('Şifremi güncelle'));
    await tester.pump();
    await tester.pump();

    expect(repo.verifyCodeCalls, 1);
    expect(repo.lastCode, '123456');
    expect(repo.updatePasswordCalls, 1);
    expect(repo.lastNewPassword, 'yenisifre1');
    expect(find.text('Şifren güncellendi.'), findsOneWidget);
    await tester.pumpAndSettle();
    tester.setSession(SessionStatus.signedIn);
    await tester.pumpAndSettle();
    expect(find.text('Takip'), findsOneWidget);
  });

  testWidgets('kod gönderme hatasında mesaj görünür, adım ilerlemez', (
    tester,
  ) async {
    final repo = FakeAuthRepository()
      ..errorToThrow = const NetworkFailure('Bağlantı kurulamadı.');
    await tester.pumpRouterApp(
      initialLocation: '/sifre-sifirla',
      session: SessionStatus.signedOut,
      overrides: [authRepositoryProvider.overrideWithValue(repo)],
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.bySemanticsLabel('E-posta'), 'a@test.com');
    await tester.tap(find.text('Kod gönder'));
    await tester.pumpAndSettle();

    expect(find.text('Bağlantı kurulamadı.'), findsOneWidget);
    expect(find.text('Şifremi güncelle'), findsNothing);
  });

  testWidgets('"Giriş ekranına dön" adımı sıfırlar ve girişe gider', (
    tester,
  ) async {
    await tester.pumpRouterApp(
      initialLocation: '/sifre-sifirla',
      session: SessionStatus.signedOut,
      overrides: [
        authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
      ],
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Giriş ekranına dön'));
    await tester.pumpAndSettle();
    expect(find.text('Hoş geldin'), findsOneWidget);
  });
}
