import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/app/theme.dart';
import 'package:yanibasi_app/features/auth/presentation/sign_up_view.dart';

Widget host({Future<void> Function(String, String, String)? onSubmit}) {
  return MaterialApp(
    theme: buildAppTheme(),
    home: MediaQuery(
      data: const MediaQueryData(
        size: Size(360, 640),
        textScaler: TextScaler.linear(1.3),
      ),
      child: Scaffold(
        body: SignUpView(
          onSubmit: onSubmit ?? (_, _, _) async {},
          onGoToSignIn: () {},
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('öğrenci projesi uyarısı görünür', (tester) async {
    await tester.pumpWidget(host());
    expect(
      find.text('Bu bir öğrenci projesidir. Gerçek sağlık bilgilerini girme.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('şifre tekrarı uyuşmazsa hata verir, çağrı yok', (tester) async {
    var called = false;
    await tester.pumpWidget(host(onSubmit: (_, _, _) async => called = true));
    await tester.enterText(find.bySemanticsLabel('Ad'), 'Ayşe');
    await tester.enterText(find.bySemanticsLabel('E-posta'), 'a@test.com');
    await tester.enterText(find.bySemanticsLabel('Şifre'), '12345678');
    await tester.enterText(find.bySemanticsLabel('Şifre tekrar'), '12345679');
    await tester.ensureVisible(find.text('Kayıt ol'));
    await tester.tap(find.text('Kayıt ol'));
    await tester.pump();
    expect(find.text('Şifreler aynı değil.'), findsOneWidget);
    expect(called, isFalse);
  });

  testWidgets('geçerli girdi onSubmit çağırır', (tester) async {
    final calls = <String>[];
    await tester.pumpWidget(
      host(onSubmit: (n, e, p) async => calls.add('$n|$e|$p')),
    );
    await tester.enterText(find.bySemanticsLabel('Ad'), 'Ayşe');
    await tester.enterText(find.bySemanticsLabel('E-posta'), 'a@test.com');
    await tester.enterText(find.bySemanticsLabel('Şifre'), '12345678');
    await tester.enterText(find.bySemanticsLabel('Şifre tekrar'), '12345678');
    await tester.ensureVisible(find.text('Kayıt ol'));
    await tester.tap(find.text('Kayıt ol'));
    await tester.pump();
    expect(calls, ['Ayşe|a@test.com|12345678']);
  });
}
