// YT7 (PNG 16): şiddet 4–5'te uyarı kutusu ve tehlike işaretleri bağlantısı;
// 3 ve altında kutu yok. Uyarı metni her durumda bir kez görünür (BY3.2 AC-2).
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:yanibasi_app/app/theme.dart';
import 'package:yanibasi_app/core/widgets/disclaimer_text.dart';
import 'package:yanibasi_app/features/content/domain/disclaimers.dart';
import 'package:yanibasi_app/features/symptoms/presentation/symptom_form_view.dart';

const _link = 'Tehlike işaretlerine bak';

Future<int Function()> _pump(WidgetTester tester) async {
  tester.view.physicalSize = const Size(360, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  var opened = 0;
  await tester.pumpWidget(
    MaterialApp(
      theme: buildAppTheme(),
      locale: const Locale('tr', 'TR'),
      supportedLocales: const [Locale('tr', 'TR')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: Scaffold(
        body: SymptomFormView(
          now: DateTime(2026, 11, 3, 10, 30),
          onSubmit: (_) async {},
          onOpenDangerSigns: () => opened++,
        ),
      ),
    ),
  );
  return () => opened;
}

Future<void> _severity(WidgetTester tester, int value) async {
  final chip = find.widgetWithText(ChoiceChip, '$value');
  await tester.ensureVisible(chip);
  await tester.tap(chip);
  await tester.pump();
}

void main() {
  setUpAll(() => initializeDateFormatting('tr_TR'));

  testWidgets('seçim yokken ve 1–3 iken kutu yok, metin altta bir kez', (
    tester,
  ) async {
    await _pump(tester);
    expect(find.text(_link), findsNothing);
    expect(find.text(Disclaimers.symptoms), findsOneWidget);
    expect(
      find.widgetWithText(DisclaimerText, Disclaimers.symptoms),
      findsOneWidget,
    );
    for (final v in [1, 2, 3]) {
      await _severity(tester, v);
      expect(find.text(_link), findsNothing, reason: '$v');
      expect(find.text(Disclaimers.symptoms), findsOneWidget, reason: '$v');
    }
  });

  testWidgets('4 ve 5 seçilince uyarı kutusu ve bağlantı; kayıt engellenmez', (
    tester,
  ) async {
    final opened = await _pump(tester);
    for (final v in [4, 5]) {
      await _severity(tester, v);
      expect(find.text(_link), findsOneWidget, reason: '$v');
      expect(find.text(Disclaimers.symptoms), findsOneWidget, reason: '$v');
      expect(find.byType(DisclaimerText), findsNothing, reason: '$v');
    }
    await tester.ensureVisible(find.text(_link));
    await tester.tap(find.text(_link));
    expect(opened(), 1);
    // Kaydet hâlâ etkin.
    final save = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Kaydet'),
    );
    expect(save.onPressed, isNotNull);

    await _severity(tester, 3);
    expect(find.text(_link), findsNothing);
  });
}
