// Duman testi: uygulama kökü açılır ve alt gezinme çubuğu görünür.
// YanibasiApp Supabase'e dokunmadığı için Supabase başlatılmaz.
// G1.1 görevinde bu dosya test/widget/app/app_smoke_test.dart ile değiştirilecek.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:yanibasi_app/main.dart';

void main() {
  testWidgets('uygulama açılır ve alt gezinme çubuğu görünür', (tester) async {
    await tester.pumpWidget(const YanibasiApp());

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Ana sayfa'), findsWidgets);
  });
}
