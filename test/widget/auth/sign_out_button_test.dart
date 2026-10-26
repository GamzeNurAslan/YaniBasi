import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/core/supabase/supabase_providers.dart';
import 'package:yanibasi_app/features/auth/data/auth_repository.dart';
import 'package:yanibasi_app/features/profile/data/profile_repository.dart';
import 'package:yanibasi_app/features/profile/domain/profile.dart';

import '../../fake/fake_auth_repository.dart';
import '../../fake/fake_profile_repository.dart';
import '../../helpers/pump_app.dart';

void main() {
  testWidgets('onaylayınca signOut çağrılır ve giriş ekranı açılır', (
    tester,
  ) async {
    final repo = FakeAuthRepository();
    await tester.pumpRouterApp(
      initialLocation: '/profil',
      overrides: [
        authRepositoryProvider.overrideWithValue(repo),
        profileRepositoryProvider.overrideWithValue(
          FakeProfileRepository(profile: const Profile(id: 'u1')),
        ),
        currentUserIdProvider.overrideWithValue('u1'),
      ],
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Çıkış yap'), 100);
    await tester.tap(find.text('Çıkış yap'));
    await tester.pumpAndSettle();
    expect(find.text('Çıkış yapmak istiyor musun?'), findsOneWidget);
    expect(repo.signOutCalls, 0);

    await tester.tap(find.text('Çıkış yap').last);
    await tester.pumpAndSettle();

    expect(repo.signOutCalls, 1);
    tester.setSession(SessionStatus.signedOut);
    await tester.pumpAndSettle();
    expect(find.text('Hoş geldin'), findsOneWidget);
  });

  testWidgets('vazgeçince signOut çağrılmaz', (tester) async {
    final repo = FakeAuthRepository();
    await tester.pumpRouterApp(
      initialLocation: '/profil',
      overrides: [
        authRepositoryProvider.overrideWithValue(repo),
        profileRepositoryProvider.overrideWithValue(
          FakeProfileRepository(profile: const Profile(id: 'u1')),
        ),
        currentUserIdProvider.overrideWithValue('u1'),
      ],
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Çıkış yap'), 100);
    await tester.tap(find.text('Çıkış yap'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Vazgeç'));
    await tester.pumpAndSettle();

    expect(repo.signOutCalls, 0);
    expect(find.text('Çıkış yapmak istiyor musun?'), findsNothing);
  });
}
