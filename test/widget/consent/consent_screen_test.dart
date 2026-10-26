import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/app/redirect.dart';
import 'package:yanibasi_app/core/errors/app_failure.dart';
import 'package:yanibasi_app/core/supabase/supabase_providers.dart';
import 'package:yanibasi_app/features/auth/data/auth_repository.dart';
import 'package:yanibasi_app/features/consent/domain/consent_texts.dart';
import 'package:yanibasi_app/features/profile/data/profile_repository.dart';
import 'package:yanibasi_app/features/profile/domain/profile.dart';

import '../../fake/fake_auth_repository.dart';
import '../../fake/fake_profile_repository.dart';
import '../../helpers/pump_app.dart';

Future<void> pumpConsent(
  WidgetTester tester,
  FakeProfileRepository profiles, {
  FakeAuthRepository? auth,
}) {
  return tester.pumpRouterApp(
    initialLocation: '/riza',
    consent: ConsentGate.missing,
    overrides: [
      profileRepositoryProvider.overrideWithValue(profiles),
      authRepositoryProvider.overrideWithValue(auth ?? FakeAuthRepository()),
      currentUserIdProvider.overrideWithValue('u1'),
    ],
  );
}

Future<void> accept(WidgetTester tester) async {
  await tester.ensureVisible(find.byType(Checkbox));
  await tester.tap(find.byType(Checkbox));
  await tester.pump();
  await tester.ensureVisible(find.text('Onayla'));
  await tester.tap(find.text('Onayla'));
}

void main() {
  testWidgets('rıza yoksa /riza açılır, onay kutusu işaretsiz', (tester) async {
    await pumpConsent(tester, FakeProfileRepository());
    await tester.pumpAndSettle();
    expect(find.text(consentTitle), findsOneWidget);
    expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isFalse);
  });

  testWidgets('onay recordConsent çağırır ve ana sayfaya geçer', (
    tester,
  ) async {
    final repo = FakeProfileRepository(profile: const Profile(id: 'u1'));
    await pumpConsent(tester, repo);
    await tester.pumpAndSettle();

    await accept(tester);
    await tester.pumpAndSettle();
    expect(repo.recordConsentCalls, 1);
    expect(repo.lastConsentVersion, currentConsentVersion);

    tester.setConsent(ConsentGate.given);
    await tester.pumpAndSettle();
    expect(find.text('Takip'), findsOneWidget);
  });

  testWidgets('hatada mesaj görünür, ekran değişmez, buton yeniden etkin', (
    tester,
  ) async {
    final repo = FakeProfileRepository(profile: const Profile(id: 'u1'))
      ..errorToThrow = const NetworkFailure('Bağlantı kurulamadı.');
    await pumpConsent(tester, repo);
    await tester.pumpAndSettle();

    await accept(tester);
    await tester.pumpAndSettle();

    expect(find.text('Bağlantı kurulamadı.'), findsOneWidget);
    expect(find.text(consentTitle), findsOneWidget);
    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNotNull);
  });

  testWidgets('gönderim sürerken ikinci çağrı yapılmaz', (tester) async {
    final repo = FakeProfileRepository(profile: const Profile(id: 'u1'))
      ..gate = Completer<void>();
    await pumpConsent(tester, repo);
    await tester.pumpAndSettle();

    await accept(tester);
    await tester.pump();
    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNull);
    expect(repo.recordConsentCalls, 1);

    repo.gate!.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('çıkış yap signOut çağırır', (tester) async {
    final auth = FakeAuthRepository();
    await pumpConsent(tester, FakeProfileRepository(), auth: auth);
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Çıkış yap'));
    await tester.tap(find.text('Çıkış yap'));
    await tester.pumpAndSettle();
    expect(auth.signOutCalls, 1);
  });
}
