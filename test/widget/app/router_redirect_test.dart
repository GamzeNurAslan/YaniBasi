import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/core/supabase/supabase_providers.dart';

import '../../helpers/pump_app.dart';

void main() {
  testWidgets('signedOut iken /takip açılınca giriş ekranı', (tester) async {
    await tester.pumpRouterApp(
      initialLocation: '/takip',
      session: SessionStatus.signedOut,
    );
    await tester.pumpAndSettle();
    expect(find.text('Hoş geldin'), findsOneWidget);
    expect(find.text('Takip'), findsNothing);
  });

  testWidgets('signedIn iken /giris açılınca ana sayfa', (tester) async {
    await tester.pumpRouterApp(initialLocation: '/giris');
    await tester.pumpAndSettle();
    expect(find.text('Hoş geldin'), findsNothing);
    expect(find.text('Takip'), findsOneWidget);
  });

  testWidgets('loading iken açılış ekranı', (tester) async {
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
}
