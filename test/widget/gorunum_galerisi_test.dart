import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/showcase/gorunum_galerisi.dart';

void main() {
  testWidgets('giriş → ana sayfa → profil akışı gezilir', (tester) async {
    await tester.pumpWidget(const GorunumGalerisi());
    expect(find.text('Hoş geldin'), findsOneWidget);
    await tester.enterText(find.byType(EditableText).at(0), 'a@test.com');
    await tester.enterText(find.byType(EditableText).at(1), '12345678');
    await tester.tap(find.text('Giriş yap'));
    await tester.pumpAndSettle();
    expect(find.text('Merhaba, Ayşe'), findsOneWidget);
    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    expect(find.text('Ayşe'), findsOneWidget);
  });
}
