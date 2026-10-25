import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/app/theme.dart';
import 'package:yanibasi_app/features/auth/presentation/sign_in_view.dart';

Widget host({
  Future<void> Function(String, String)? onSubmit,
  bool isSubmitting = false,
  String? errorMessage,
  double scale = 1,
}) {
  return MaterialApp(
    theme: buildAppTheme(),
    home: MediaQuery(
      data: MediaQueryData(
        size: const Size(360, 640),
        textScaler: TextScaler.linear(scale),
      ),
      child: Scaffold(
        body: SignInView(
          onSubmit: onSubmit ?? (_, _) async {},
          onGoToSignUp: () {},
          onForgotPassword: () {},
          isSubmitting: isSubmitting,
          errorMessage: errorMessage,
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('geçerli girdi onSubmit çağırır', (tester) async {
    final calls = <String>[];
    await tester.pumpWidget(host(onSubmit: (e, p) async => calls.add('$e|$p')));
    await tester.enterText(find.bySemanticsLabel('E-posta'), 'a@test.com');
    await tester.enterText(find.bySemanticsLabel('Şifre'), '12345678');
    await tester.tap(find.text('Giriş yap'));
    await tester.pump();
    expect(calls, ['a@test.com|12345678']);
  });

  testWidgets('boş e-posta ve kısa şifre hata verir, çağrı yok', (
    tester,
  ) async {
    var called = false;
    await tester.pumpWidget(host(onSubmit: (_, _) async => called = true));
    await tester.tap(find.text('Giriş yap'));
    await tester.pump();
    expect(find.text('E-posta adresini yaz.'), findsOneWidget);
    await tester.enterText(find.bySemanticsLabel('E-posta'), 'ayse');
    await tester.enterText(find.bySemanticsLabel('Şifre'), '123');
    await tester.tap(find.text('Giriş yap'));
    await tester.pump();
    expect(find.text('Geçerli bir e-posta adresi gir.'), findsOneWidget);
    expect(find.text('Şifre en az 8 karakter olmalı.'), findsOneWidget);
    expect(called, isFalse);
  });

  testWidgets('gönderimde buton devre dışı, gösterge var', (tester) async {
    await tester.pumpWidget(host(isSubmitting: true));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNull);
  });

  testWidgets('errorMessage görünür', (tester) async {
    await tester.pumpWidget(host(errorMessage: 'E-posta veya şifre hatalı.'));
    expect(find.text('E-posta veya şifre hatalı.'), findsOneWidget);
  });

  testWidgets('bağlantılar ve 1.3 ölçekte taşma yok', (tester) async {
    await tester.pumpWidget(host(scale: 1.3));
    expect(find.text('Hesabın yok mu? Kayıt ol'), findsOneWidget);
    expect(find.text('Şifremi unuttum'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
