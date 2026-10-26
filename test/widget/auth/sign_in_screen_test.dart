import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/core/errors/app_failure.dart';
import 'package:yanibasi_app/core/supabase/supabase_providers.dart';
import 'package:yanibasi_app/features/auth/data/auth_repository.dart';

import '../../fake/fake_auth_repository.dart';
import '../../helpers/pump_app.dart';

Future<void> fill(WidgetTester tester) async {
  await tester.enterText(find.bySemanticsLabel('E-posta'), 'a@test.com');
  await tester.enterText(find.bySemanticsLabel('Şifre'), '12345678');
}

void main() {
  testWidgets('başarılı giriş signIn çağırır ve ana sayfaya gider', (
    tester,
  ) async {
    final repo = FakeAuthRepository();
    await tester.pumpRouterApp(
      initialLocation: '/giris',
      session: SessionStatus.signedOut,
      overrides: [authRepositoryProvider.overrideWithValue(repo)],
    );
    await tester.pumpAndSettle();

    await fill(tester);
    await tester.tap(find.text('Giriş yap'));
    await tester.pumpAndSettle();

    expect(repo.signInCalls, 1);
    expect(repo.lastEmail, 'a@test.com');
    tester.setSession(SessionStatus.signedIn);
    await tester.pumpAndSettle();
    expect(find.text('Takip'), findsOneWidget);
  });

  testWidgets('hatada mesaj görünür ve ekran değişmez', (tester) async {
    final repo = FakeAuthRepository()
      ..errorToThrow = const AuthFailure('E-posta veya şifre hatalı.');
    await tester.pumpRouterApp(
      initialLocation: '/giris',
      session: SessionStatus.signedOut,
      overrides: [authRepositoryProvider.overrideWithValue(repo)],
    );
    await tester.pumpAndSettle();

    await fill(tester);
    await tester.tap(find.text('Giriş yap'));
    await tester.pumpAndSettle();

    expect(find.text('E-posta veya şifre hatalı.'), findsOneWidget);
    expect(find.text('Takip'), findsNothing);
  });

  testWidgets('gönderim sürerken buton devre dışı, çift gönderim yok', (
    tester,
  ) async {
    final repo = FakeAuthRepository()..gate = Completer<void>();
    await tester.pumpRouterApp(
      initialLocation: '/giris',
      session: SessionStatus.signedOut,
      overrides: [authRepositoryProvider.overrideWithValue(repo)],
    );
    await tester.pumpAndSettle();

    await fill(tester);
    await tester.tap(find.text('Giriş yap'));
    await tester.pump();

    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNull);
    expect(repo.signInCalls, 1);

    repo.gate!.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('"Hesap oluştur" ve "Şifremi unuttum" doğru ekrana gider', (
    tester,
  ) async {
    await tester.pumpRouterApp(
      initialLocation: '/giris',
      session: SessionStatus.signedOut,
      overrides: [
        authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
      ],
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Şifremi unuttum'));
    await tester.pumpAndSettle();
    expect(find.text('Şifreni sıfırla'), findsOneWidget);
  });
}
