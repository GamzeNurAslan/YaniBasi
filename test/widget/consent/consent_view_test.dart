import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/app/theme.dart';
import 'package:yanibasi_app/features/consent/domain/consent_texts.dart';
import 'package:yanibasi_app/features/consent/presentation/consent_view.dart';

Widget host({
  VoidCallback? onAccept,
  VoidCallback? onSignOut,
  bool isSubmitting = false,
  String? errorMessage,
}) {
  return MaterialApp(
    theme: buildAppTheme(),
    home: MediaQuery(
      data: const MediaQueryData(
        size: Size(360, 640),
        textScaler: TextScaler.linear(1.3),
      ),
      child: Scaffold(
        body: ConsentView(
          onAccept: onAccept ?? () {},
          onSignOut: onSignOut ?? () {},
          isSubmitting: isSubmitting,
          errorMessage: errorMessage,
        ),
      ),
    ),
  );
}

FilledButton onaylaButton(WidgetTester tester) =>
    tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Onayla'));

void main() {
  testWidgets('onay kutusu işaretsiz başlar, buton devre dışıdır', (
    tester,
  ) async {
    await tester.pumpWidget(host());
    expect(
      tester.widget<CheckboxListTile>(find.byType(CheckboxListTile)).value,
      isFalse,
    );
    expect(onaylaButton(tester).onPressed, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('kutu işaretlenince onAccept çağrılır', (tester) async {
    var accepted = 0;
    await tester.pumpWidget(host(onAccept: () => accepted++));
    await tester.ensureVisible(find.byType(CheckboxListTile));
    await tester.tap(find.byType(CheckboxListTile));
    await tester.pump();
    expect(onaylaButton(tester).onPressed, isNotNull);
    await tester.ensureVisible(find.widgetWithText(FilledButton, 'Onayla'));
    await tester.tap(find.widgetWithText(FilledButton, 'Onayla'));
    expect(accepted, 1);
  });

  testWidgets('kutu geri alınırsa buton yeniden devre dışı olur', (
    tester,
  ) async {
    await tester.pumpWidget(host());
    await tester.ensureVisible(find.byType(CheckboxListTile));
    await tester.tap(find.byType(CheckboxListTile));
    await tester.pump();
    await tester.ensureVisible(find.byType(CheckboxListTile));
    await tester.tap(find.byType(CheckboxListTile));
    await tester.pump();
    expect(onaylaButton(tester).onPressed, isNull);
  });

  testWidgets('öğrenci projesi uyarısı ve rıza metni görünür', (tester) async {
    await tester.pumpWidget(host());
    expect(
      find.text('Bu bir öğrenci projesidir. Gerçek sağlık bilgilerini girme.'),
      findsOneWidget,
    );
    expect(find.text(consentTitle), findsOneWidget);
    expect(find.text(consentCheckboxLabel), findsOneWidget);
  });

  testWidgets('çıkış yap düğmesi onSignOut çağırır', (tester) async {
    var signedOut = 0;
    await tester.pumpWidget(host(onSignOut: () => signedOut++));
    await tester.ensureVisible(find.text('Çıkış yap'));
    await tester.tap(find.text('Çıkış yap'));
    expect(signedOut, 1);
  });

  testWidgets('hata mesajı gösterilir', (tester) async {
    await tester.pumpWidget(host(errorMessage: 'Kaydedilemedi.'));
    expect(find.text('Kaydedilemedi.'), findsOneWidget);
  });

  testWidgets('gönderilirken onay kutusu ve çıkış devre dışıdır', (
    tester,
  ) async {
    await tester.pumpWidget(host(isSubmitting: true));
    expect(
      tester.widget<CheckboxListTile>(find.byType(CheckboxListTile)).onChanged,
      isNull,
    );
    expect(
      tester.widget<OutlinedButton>(find.byType(OutlinedButton)).onPressed,
      isNull,
    );
  });
}
