import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/app/theme.dart';
import 'package:yanibasi_app/features/profile/presentation/profile_view.dart';

Widget host({
  String? name = 'Ayşe',
  bool consent = true,
  Future<void> Function(String)? onSave,
}) {
  return MaterialApp(
    theme: buildAppTheme(),
    home: MediaQuery(
      data: const MediaQueryData(
        size: Size(360, 640),
        textScaler: TextScaler.linear(1.3),
      ),
      child: Scaffold(
        body: ProfileView(
          displayName: name,
          email: 'ayse.demo@example.com',
          hasConsent: consent,
          consentAt: DateTime(2026, 10, 20),
          onSaveDisplayName: onSave ?? (_) async {},
          onEditPregnancy: () {},
          signOutButton: OutlinedButton(
            onPressed: () {},
            child: const Text('Çıkış yap'),
          ),
        ),
      ),
    ),
  );
}

void main() {
  group('bağlantılar', baglantilarTestleri);
  testWidgets('ad, e-posta, rıza tarihi ve çıkış görünür', (tester) async {
    await tester.pumpWidget(host());
    expect(find.text('Ayşe'), findsOneWidget);
    // YT9: e-posta maskeli (PNG 20).
    expect(find.text('ay•••••@example.com'), findsOneWidget);
    expect(find.text('ayse.demo@example.com'), findsNothing);
    expect(find.text('Verildi · 20 Ekim 2026'), findsOneWidget);
    expect(find.text('Gebelik bilgileri'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Çıkış yap'), 100);
    expect(tester.takeException(), isNull);
  });

  testWidgets('rıza yoksa belirtilir', (tester) async {
    await tester.pumpWidget(host(consent: false));
    expect(find.textContaining('verilmedi'), findsOneWidget);
  });

  testWidgets('ad düzenlenir ve kaydedilir', (tester) async {
    final saved = <String>[];
    await tester.pumpWidget(host(onSave: (n) async => saved.add(n)));
    await tester.tap(find.byTooltip('Adı düzenle'));
    await tester.pump();
    await tester.enterText(find.byType(TextFormField), 'Zeynep');
    await tester.tap(find.text('Kaydet'));
    await tester.pump();
    expect(saved, ['Zeynep']);
  });

  testWidgets('boş ad kaydedilmez', (tester) async {
    final saved = <String>[];
    await tester.pumpWidget(host(onSave: (n) async => saved.add(n)));
    await tester.tap(find.byTooltip('Adı düzenle'));
    await tester.pump();
    await tester.enterText(find.byType(TextFormField), ' ');
    await tester.tap(find.text('Kaydet'));
    await tester.pump();
    expect(find.text('Adını yaz.'), findsOneWidget);
    expect(saved, isEmpty);
  });
}

void baglantilarTestleri() {
  testWidgets('YT12: "Bağlı kaynaklar" satırı callback verilince görünür', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    var opened = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: ProfileView(
            hasConsent: true,
            onSaveDisplayName: (_) async {},
            onOpenConnectedSources: () => opened++,
            onOpenReminders: () {},
            signOutButton: const SizedBox(),
          ),
        ),
      ),
    );
    expect(find.text('Hatırlatıcılar'), findsOneWidget);
    await tester.tap(find.text('Bağlı kaynaklar'));
    expect(opened, 1);
  });
}
