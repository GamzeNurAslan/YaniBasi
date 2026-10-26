import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:yanibasi_app/app/app.dart';
import 'package:yanibasi_app/app/config_error_app.dart';

void main() {
  testWidgets('uygulama kabuğu ve dört sekme görünür', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: YanibasiApp()));

    await tester.pumpAndSettle();

    expect(find.text('Ana sayfa'), findsWidgets);
    expect(find.text('Takip'), findsOneWidget);
    expect(find.text('Randevular'), findsOneWidget);
    expect(find.text('Profil'), findsOneWidget);

    await tester.tap(find.text('Takip'));
    await tester.pumpAndSettle();

    expect(find.text('Yakında'), findsOneWidget);
  });

  testWidgets('yapılandırma hatası ekranı görünür', (tester) async {
    await tester.pumpWidget(
      const ConfigErrorApp(problems: ['SUPABASE_URL eksik']),
    );

    expect(find.text('Yapılandırma eksik'), findsOneWidget);
    expect(find.text('• SUPABASE_URL eksik'), findsOneWidget);
  });
}
