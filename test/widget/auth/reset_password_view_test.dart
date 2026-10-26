import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/app/theme.dart';
import 'package:yanibasi_app/features/auth/presentation/reset_password_view.dart';

Widget host({
  required bool codeSent,
  Future<void> Function(String)? onSendCode,
  Future<void> Function(String, String)? onConfirm,
}) {
  return MaterialApp(
    theme: buildAppTheme(),
    home: MediaQuery(
      data: const MediaQueryData(
        size: Size(360, 640),
        textScaler: TextScaler.linear(1.3),
      ),
      child: Scaffold(
        body: ResetPasswordView(
          codeSent: codeSent,
          email: 'a@test.com',
          onSendCode: onSendCode ?? (_) async {},
          onConfirm: onConfirm ?? (_, _) async {},
          onResendCode: () {},
          onBackToSignIn: () {},
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('1. adım: e-posta ve Kod gönder', (tester) async {
    final sent = <String>[];
    await tester.pumpWidget(
      host(codeSent: false, onSendCode: (e) async => sent.add(e)),
    );
    expect(find.text('Kod gönder'), findsOneWidget);
    expect(find.text('Şifremi güncelle'), findsNothing);
    await tester.tap(find.text('Kod gönder'));
    await tester.pump();
    expect(sent, ['a@test.com']);
  });

  testWidgets('2. adım: kod ve yeni şifre', (tester) async {
    final calls = <String>[];
    await tester.pumpWidget(
      host(codeSent: true, onConfirm: (c, p) async => calls.add('$c|$p')),
    );
    expect(find.text('Kod gönder'), findsNothing);
    expect(find.text('Kodu tekrar gönder'), findsOneWidget);
    await tester.enterText(find.bySemanticsLabel('Kod'), '123456');
    await tester.enterText(find.bySemanticsLabel('Yeni şifre'), '12345678');
    await tester.enterText(
      find.bySemanticsLabel('Yeni şifre tekrar'),
      '12345678',
    );
    await tester.ensureVisible(find.text('Şifremi güncelle'));
    await tester.tap(find.text('Şifremi güncelle'));
    await tester.pump();
    expect(calls, ['123456|12345678']);
    expect(tester.takeException(), isNull);
  });

  testWidgets('2. adım: eksik kod hata verir', (tester) async {
    var called = false;
    await tester.pumpWidget(
      host(codeSent: true, onConfirm: (_, _) async => called = true),
    );
    await tester.enterText(find.bySemanticsLabel('Kod'), '123');
    await tester.ensureVisible(find.text('Şifremi güncelle'));
    await tester.tap(find.text('Şifremi güncelle'));
    await tester.pump();
    expect(find.text('6 haneli kodu yaz.'), findsOneWidget);
    expect(called, isFalse);
  });
}
