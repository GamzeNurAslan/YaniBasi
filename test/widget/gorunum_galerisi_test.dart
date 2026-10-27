import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:yanibasi_app/features/consent/domain/consent_texts.dart';
import 'package:yanibasi_app/showcase/gorunum_galerisi.dart';

Future<void> girisYap(WidgetTester tester, String e, String p) async {
  await tester.enterText(find.byType(EditableText).at(0), e);
  await tester.enterText(find.byType(EditableText).at(1), p);
  await tester.tap(find.text('Giriş yap'));
  await tester.pumpAndSettle();
}

Finder onaylaButonu() => find.widgetWithText(FilledButton, 'Onayla');

Future<void> kutuyuIsaretle(WidgetTester tester) async {
  await tester.ensureVisible(find.byType(Checkbox));
  await tester.tap(find.byType(Checkbox));
  await tester.pump();
}

Future<void> onaylaDokun(WidgetTester tester) async {
  await tester.ensureVisible(onaylaButonu());
  await tester.tap(onaylaButonu());
  await tester.pumpAndSettle();
}

bool onaylaAcik(WidgetTester tester) =>
    tester.widget<FilledButton>(onaylaButonu()).onPressed != null;

/// Başlangıç formu açıksa bugünün tarihiyle doldurup gönderir.
Future<void> baslangicDoldur(WidgetTester tester) async {
  if (find.text('Başla').evaluate().isEmpty) return;
  await tester.ensureVisible(find.text('Son adet tarihi'));
  await tester.tap(find.text('Son adet tarihi'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Tamam'));
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.text('Başla'));
  await tester.tap(find.text('Başla'));
  await tester.pumpAndSettle();
}

Future<void> rizaVer(WidgetTester tester) async {
  await kutuyuIsaretle(tester);
  await onaylaDokun(tester);
  await baslangicDoldur(tester);
}

Future<void> profileGit(WidgetTester tester) async {
  await tester.tap(find.text('Profil'));
  await tester.pumpAndSettle();
}

Future<void> rizayiGeriAlDugmesi(WidgetTester tester) async {
  await tester.ensureVisible(find.text('Rızamı geri al'));
  await tester.tap(find.text('Rızamı geri al'));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() => initializeDateFormatting('tr_TR'));

  testWidgets('demo bilgileri ekranda yazar', (tester) async {
    await tester.pumpWidget(const GorunumGalerisi());
    expect(find.textContaining(demoEposta), findsOneWidget);
    expect(find.textContaining(demoSifre), findsOneWidget);
  });

  testWidgets('doğru bilgiyle önce rıza ekranı gelir, onaylanınca ana sayfa', (
    tester,
  ) async {
    await tester.pumpWidget(const GorunumGalerisi());
    await girisYap(tester, demoEposta, demoSifre);

    expect(find.text(consentTitle), findsOneWidget);
    expect(find.text('Merhaba, Ayşe'), findsNothing);
    expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isFalse);
    expect(onaylaAcik(tester), isFalse);

    await onaylaDokun(tester);
    expect(find.text(consentTitle), findsOneWidget);

    await kutuyuIsaretle(tester);
    expect(onaylaAcik(tester), isTrue);

    await onaylaDokun(tester);
    expect(find.text('Hoş geldin, birlikte başlayalım'), findsOneWidget);
    expect(find.text('Merhaba, Ayşe'), findsNothing);

    await baslangicDoldur(tester);
    expect(find.text('Merhaba, Ayşe'), findsOneWidget);

    await profileGit(tester);
    expect(find.text('Ayşe'), findsOneWidget);
    expect(find.text('Rızamı geri al'), findsOneWidget);
  });

  testWidgets('profilden gebelik düzenlenir ve sonlandırınca başlangıç formu '
      'döner', (tester) async {
    await tester.pumpWidget(const GorunumGalerisi());
    await girisYap(tester, demoEposta, demoSifre);
    await rizaVer(tester);
    await profileGit(tester);

    await tester.ensureVisible(find.text('Gebelik bilgilerini düzenle'));
    await tester.tap(find.text('Gebelik bilgilerini düzenle'));
    await tester.pumpAndSettle();
    expect(find.text('Kaydet'), findsOneWidget);

    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle();
    expect(find.text('Gebelik bilgileri'), findsNothing);

    await tester.ensureVisible(find.text('Gebelik bilgilerini düzenle'));
    await tester.tap(find.text('Gebelik bilgilerini düzenle'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Gebelik takibini sonlandır'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Takibi sonlandır'));
    await tester.pumpAndSettle();

    expect(find.text('Hoş geldin, birlikte başlayalım'), findsOneWidget);
  });

  testWidgets('rıza ekranında çıkış giriş ekranına döner', (tester) async {
    await tester.pumpWidget(const GorunumGalerisi());
    await girisYap(tester, demoEposta, demoSifre);
    await tester.ensureVisible(find.text('Çıkış yap'));
    await tester.tap(find.text('Çıkış yap'));
    await tester.pumpAndSettle();

    expect(find.text(consentTitle), findsNothing);
    expect(find.textContaining(demoEposta), findsOneWidget);
  });

  testWidgets('kayıttan sonra rıza istenir', (tester) async {
    await tester.pumpWidget(const GorunumGalerisi());
    await tester.ensureVisible(find.text('Hesabın yok mu? Kayıt ol'));
    await tester.tap(find.text('Hesabın yok mu? Kayıt ol'));
    await tester.pumpAndSettle();
    final alanlar = find.byType(EditableText);
    await tester.enterText(alanlar.at(0), 'Zeynep');
    await tester.enterText(alanlar.at(1), 'zeynep.demo@example.com');
    await tester.enterText(alanlar.at(2), 'demo12345');
    await tester.enterText(alanlar.at(3), 'demo12345');
    final kayit = find.widgetWithText(FilledButton, 'Kayıt ol');
    await tester.ensureVisible(kayit);
    await tester.tap(kayit);
    await tester.pumpAndSettle();

    expect(find.text(consentTitle), findsOneWidget);
    expect(onaylaAcik(tester), isFalse);
    await rizaVer(tester);
    expect(find.text('Merhaba, Zeynep'), findsOneWidget);
  });

  testWidgets('rıza geri alınırken vazgeçilirse profilde kalınır', (
    tester,
  ) async {
    await tester.pumpWidget(const GorunumGalerisi());
    await girisYap(tester, demoEposta, demoSifre);
    await rizaVer(tester);
    await profileGit(tester);
    await rizayiGeriAlDugmesi(tester);

    expect(find.text('Rızanı geri almak istiyor musun?'), findsOneWidget);
    await tester.tap(find.text('Vazgeç'));
    await tester.pumpAndSettle();

    expect(find.text('Rızanı geri almak istiyor musun?'), findsNothing);
    expect(find.text(consentTitle), findsNothing);
    expect(find.text('Rızamı geri al'), findsOneWidget);
  });

  testWidgets('rıza geri alınınca rıza ekranına döner, kutu işaretsizdir', (
    tester,
  ) async {
    await tester.pumpWidget(const GorunumGalerisi());
    await girisYap(tester, demoEposta, demoSifre);
    await rizaVer(tester);
    await profileGit(tester);
    await rizayiGeriAlDugmesi(tester);
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Rızamı geri al'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(consentTitle), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isFalse);
    expect(onaylaAcik(tester), isFalse);

    await rizaVer(tester);
    expect(find.text('Merhaba, Ayşe'), findsOneWidget);
  });

  testWidgets('profilde çıkış giriş ekranına döner, rıza bellekte kalır', (
    tester,
  ) async {
    await tester.pumpWidget(const GorunumGalerisi());
    await girisYap(tester, demoEposta, demoSifre);
    await rizaVer(tester);
    await profileGit(tester);
    await tester.ensureVisible(find.text('Çıkış yap'));
    await tester.tap(find.text('Çıkış yap'));
    await tester.pumpAndSettle();

    expect(find.textContaining(demoEposta), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);

    await girisYap(tester, demoEposta, demoSifre);
    expect(find.text(consentTitle), findsNothing);
    expect(find.text('Merhaba, Ayşe'), findsOneWidget);
  });

  testWidgets('yanlış bilgide yönlenmez, hata görünür', (tester) async {
    await tester.pumpWidget(const GorunumGalerisi());
    await girisYap(tester, 'baska@test.com', 'yanlis1234');
    expect(find.text('E-posta veya şifre hatalı.'), findsOneWidget);
    expect(find.text(consentTitle), findsNothing);
    expect(find.text('Merhaba, Ayşe'), findsNothing);
  });
}
