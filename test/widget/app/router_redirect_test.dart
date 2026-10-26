import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/core/supabase/supabase_providers.dart';

import '../../helpers/pump_app.dart';

void main() {
  testWidgets('oturumsuz kullanıcı giriş ekranına yönlendirilir', (
    tester,
  ) async {
    await tester.pumpRouterApp(
      initialLocation: '/takip',
      overrides: [
        sessionStatusProvider.overrideWithValue(SessionStatus.signedOut),
      ],
    );

    await tester.pumpAndSettle();

    expect(find.text('Hoş geldin'), findsOneWidget);
  });

  testWidgets('oturum açmış kullanıcı girişten ana sayfaya yönlendirilir', (
    tester,
  ) async {
    await tester.pumpRouterApp(
      initialLocation: '/giris',
      overrides: [
        sessionStatusProvider.overrideWithValue(SessionStatus.signedIn),
      ],
    );

    await tester.pumpAndSettle();

    expect(find.text('Ana sayfa'), findsWidgets);
  });
}
