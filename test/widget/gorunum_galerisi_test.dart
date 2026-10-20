import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/showcase/gorunum_galerisi.dart';

Future<void> girisYap(WidgetTester tester, String e, String p) async {
  await tester.enterText(find.byType(EditableText).at(0), e);
  await tester.enterText(find.byType(EditableText).at(1), p);
  await tester.tap(find.text('Giriş yap'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('demo bilgileri ekranda yazar', (tester) async {
    await tester.pumpWidget(const GorunumGalerisi());
    expect(find.textContaining(demoEposta), findsOneWidget);
    expect(find.textContaining(demoSifre), findsOneWidget);
  });

  testWidgets('doğru bilgiyle ana sayfaya yönlenir, profile geçilir', (
    tester,
  ) async {
    await tester.pumpWidget(const GorunumGalerisi());
    await girisYap(tester, demoEposta, demoSifre);
    expect(find.text('Merhaba, Ayşe'), findsOneWidget);
    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    expect(find.text('Ayşe'), findsOneWidget);
  });

  testWidgets('yanlış bilgide yönlenmez, hata görünür', (tester) async {
    await tester.pumpWidget(const GorunumGalerisi());
    await girisYap(tester, 'baska@test.com', 'yanlis1234');
    expect(find.text('E-posta veya şifre hatalı.'), findsOneWidget);
    expect(find.text('Merhaba, Ayşe'), findsNothing);
  });
}
