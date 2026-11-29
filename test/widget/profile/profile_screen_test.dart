import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/core/errors/app_failure.dart';
import 'package:yanibasi_app/core/supabase/supabase_providers.dart';
import 'package:yanibasi_app/features/auth/data/auth_repository.dart';
import 'package:yanibasi_app/features/profile/data/profile_repository.dart';
import 'package:yanibasi_app/features/profile/domain/profile.dart';
import 'package:yanibasi_app/features/profile/presentation/profile_screen.dart';

import '../../fake/fake_auth_repository.dart';
import '../../fake/fake_profile_repository.dart';
import '../../helpers/pump_app.dart';

Future<void> pumpScreen(
  WidgetTester tester,
  FakeProfileRepository repo, {
  FakeAuthRepository? auth,
}) {
  return tester.pumpApp(
    const ProfileScreen(),
    overrides: [
      profileRepositoryProvider.overrideWithValue(repo),
      authRepositoryProvider.overrideWithValue(auth ?? FakeAuthRepository()),
      currentUserIdProvider.overrideWithValue('u1'),
    ],
  );
}

void main() {
  testWidgets('yüklenirken gösterge, sonra ad ve e-posta görünür', (
    tester,
  ) async {
    final repo = FakeProfileRepository(
      profile: const Profile(id: 'u1', displayName: 'Ayşe'),
    )..gate = Completer<void>();
    await pumpScreen(tester, repo);
    await tester.pump();
    expect(find.bySemanticsLabel('Yükleniyor'), findsOneWidget);

    repo.gate!.complete();
    await tester.pumpAndSettle();
    expect(find.text('Ayşe'), findsOneWidget);
    // YT9: e-posta maskeli (PNG 20).
    expect(find.text('ay•••••@example.com'), findsOneWidget);
    expect(find.text('ayse.demo@example.com'), findsNothing);
  });

  testWidgets('hata mesajı görünür, tekrar dene yeniden okur', (tester) async {
    final repo = FakeProfileRepository(
      profile: const Profile(id: 'u1', displayName: 'Ayşe'),
    )..errorToThrow = const NetworkFailure('Bağlantı kurulamadı.');
    await pumpScreen(tester, repo);
    await tester.pumpAndSettle();
    expect(find.text('Bağlantı kurulamadı.'), findsOneWidget);

    repo.errorToThrow = null;
    await tester.tap(find.text('Tekrar dene'));
    await tester.pumpAndSettle();
    expect(find.text('Ayşe'), findsOneWidget);
  });

  testWidgets('profil satırı yoksa boş durum gösterilir', (tester) async {
    await pumpScreen(tester, FakeProfileRepository());
    await tester.pumpAndSettle();
    expect(find.text('Profil bulunamadı.'), findsOneWidget);
  });

  testWidgets('ad kaydetme fake repository\'ye ulaşır ve yeni ad görünür', (
    tester,
  ) async {
    final repo = FakeProfileRepository(
      profile: const Profile(id: 'u1', displayName: 'Ayşe'),
    );
    await pumpScreen(tester, repo);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Adı düzenle'));
    await tester.pump();
    await tester.enterText(find.byType(TextFormField), 'Zeynep');
    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle();

    expect(repo.updateNameCalls, 1);
    expect(repo.lastName, 'Zeynep');
    expect(find.text('Zeynep'), findsOneWidget);
  });

  testWidgets('51 karakterlik ad engellenir, repository çağrılmaz', (
    tester,
  ) async {
    final repo = FakeProfileRepository(
      profile: const Profile(id: 'u1', displayName: 'Ayşe'),
    );
    await pumpScreen(tester, repo);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Adı düzenle'));
    await tester.pump();
    await tester.enterText(find.byType(TextFormField), 'a' * 51);
    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle();

    expect(repo.updateNameCalls, 0);
  });

  testWidgets('kaydetme hatasında mesaj SnackBar ile gösterilir', (
    tester,
  ) async {
    final repo = FakeProfileRepository(
      profile: const Profile(id: 'u1', displayName: 'Ayşe'),
    );
    await pumpScreen(tester, repo);
    await tester.pumpAndSettle();

    repo.errorToThrow = const NetworkFailure('Bağlantı kurulamadı.');
    await tester.tap(find.byTooltip('Adı düzenle'));
    await tester.pump();
    await tester.enterText(find.byType(TextFormField), 'Zeynep');
    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle();

    expect(find.text('Bağlantı kurulamadı.'), findsOneWidget);
  });

  testWidgets('Rızamı geri al: onaylanınca withdrawConsent çağrılır', (
    tester,
  ) async {
    final repo = FakeProfileRepository(
      profile: Profile(
        id: 'u1',
        displayName: 'Ayşe',
        healthDataConsentAt: DateTime(2026, 10, 20),
        consentVersion: '2026-10-v1',
      ),
    );
    await pumpScreen(tester, repo);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Rızamı geri al'));
    await tester.pumpAndSettle();
    expect(find.textContaining('yeniden onay vermen gerekir'), findsOneWidget);
    expect(repo.withdrawCalls, 0);
    // YT9 (PNG 23): geri alma üstte, "Vazgeç" (ana) altta.
    final inDialog = find.byType(AlertDialog);
    expect(
      tester
          .getTopLeft(
            find.descendant(
              of: inDialog,
              matching: find.text('Rızamı geri al'),
            ),
          )
          .dy,
      lessThan(
        tester
            .getTopLeft(
              find.descendant(of: inDialog, matching: find.text('Vazgeç')),
            )
            .dy,
      ),
    );

    await tester.tap(find.text('Rızamı geri al').last);
    await tester.pumpAndSettle();
    expect(repo.withdrawCalls, 1);
    expect(find.text('Rızamı geri al'), findsNothing);
  });

  testWidgets('Rızamı geri al: vazgeçince hiçbir şey olmaz', (tester) async {
    final repo = FakeProfileRepository(
      profile: Profile(
        id: 'u1',
        healthDataConsentAt: DateTime(2026, 10, 20),
        consentVersion: '2026-10-v1',
      ),
    );
    await pumpScreen(tester, repo);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Rızamı geri al'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Vazgeç'));
    await tester.pumpAndSettle();
    expect(repo.withdrawCalls, 0);
  });
}
