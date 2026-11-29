import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/core/errors/app_failure.dart';
import 'package:yanibasi_app/core/supabase/supabase_providers.dart';
import 'package:yanibasi_app/features/auth/data/auth_repository.dart';

import '../../fake/fake_auth_repository.dart';
import '../../helpers/pump_app.dart';

Future<void> fill(WidgetTester tester) async {
  await tester.enterText(find.bySemanticsLabel('Ad'), 'Ayşe');
  await tester.enterText(find.bySemanticsLabel('E-posta'), 'ayse@test.com');
  await tester.enterText(find.bySemanticsLabel('Şifre').first, '12345678');
  await tester.enterText(find.bySemanticsLabel('Şifre tekrar'), '12345678');
}

void main() {
  testWidgets('başarılı kayıt signUp çağırır ve ana sayfaya gider', (
    tester,
  ) async {
    final repo = FakeAuthRepository();
    await tester.pumpRouterApp(
      initialLocation: '/kayit',
      session: SessionStatus.signedOut,
      overrides: [authRepositoryProvider.overrideWithValue(repo)],
    );
    await tester.pumpAndSettle();

    await fill(tester);
    await tester.ensureVisible(find.text('Kayıt ol').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kayıt ol').last);
    await tester.pumpAndSettle();

    expect(repo.signUpCalls, 1);
    expect(repo.lastDisplayName, 'Ayşe');
    expect(repo.lastEmail, 'ayse@test.com');
    tester.setSession(SessionStatus.signedIn);
    await tester.pumpAndSettle();
    expect(find.text('Takip'), findsOneWidget);
  });

  testWidgets('kayıt hatasında mesaj görünür ve ekran değişmez', (
    tester,
  ) async {
    final repo = FakeAuthRepository()
      ..errorToThrow = const ConflictFailure('Bu e-posta zaten kayıtlı.');
    await tester.pumpRouterApp(
      initialLocation: '/kayit',
      session: SessionStatus.signedOut,
      overrides: [authRepositoryProvider.overrideWithValue(repo)],
    );
    await tester.pumpAndSettle();

    await fill(tester);
    await tester.ensureVisible(find.text('Kayıt ol').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kayıt ol').last);
    await tester.pumpAndSettle();

    expect(find.text('Bu e-posta zaten kayıtlı.'), findsOneWidget);
    expect(find.text('Takip'), findsNothing);
  });
}
