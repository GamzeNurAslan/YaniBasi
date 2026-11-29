import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:yanibasi_app/app/theme.dart';
import 'package:yanibasi_app/features/content/domain/disclaimers.dart';
import 'package:yanibasi_app/features/symptoms/domain/symptom_input.dart';
import 'package:yanibasi_app/features/symptoms/domain/symptom_type.dart';
import 'package:yanibasi_app/features/symptoms/presentation/symptom_form_view.dart';

final now = DateTime(2026, 11, 3, 10, 30);

Widget host(Widget view) {
  return MaterialApp(
    theme: buildAppTheme(),
    locale: const Locale('tr', 'TR'),
    supportedLocales: const [Locale('tr', 'TR')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    home: MediaQuery(
      data: const MediaQueryData(
        size: Size(360, 800),
        textScaler: TextScaler.linear(1.3),
      ),
      child: Scaffold(body: view),
    ),
  );
}

Future<List<SymptomInput>> pump(
  WidgetTester tester, {
  bool isSubmitting = false,
  String? errorMessage,
}) async {
  final calls = <SymptomInput>[];
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    host(
      SymptomFormView(
        now: now,
        isSubmitting: isSubmitting,
        errorMessage: errorMessage,
        onSubmit: (i) async => calls.add(i),
      ),
    ),
  );
  return calls;
}

Future<void> tapText(WidgetTester tester, String text) async {
  // Düzen ilk kaydırmadan sonra yer değiştirebilir (alan odağı); iki kez görünür yap.
  await tester.ensureVisible(find.text(text));
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.text(text));
  await tester.pumpAndSettle();
  await tester.tap(find.text(text));
  await tester.pump();
}

void main() {
  setUpAll(() => initializeDateFormatting('tr_TR'));

  testWidgets('uyarı metni her zaman görünür', (tester) async {
    await pump(tester);
    expect(find.text(Disclaimers.symptoms), findsOneWidget);
    await tapText(tester, 'Kaydet');
    expect(find.text(Disclaimers.symptoms), findsOneWidget);
  });

  testWidgets('uyarı metni gönderilirken ve hata varken de görünür', (
    tester,
  ) async {
    await pump(tester, isSubmitting: true, errorMessage: 'Kaydedilemedi.');
    expect(find.text(Disclaimers.symptoms), findsOneWidget);
    expect(find.text('Kaydedilemedi.'), findsOneWidget);
  });

  testWidgets('geçerli form onSubmit çağırır, boş not null gider', (
    tester,
  ) async {
    final calls = await pump(tester);
    await tapText(tester, 'Bulantı');
    await tapText(tester, '3');
    await tapText(tester, 'Kaydet');
    expect(calls, hasLength(1));
    expect(calls.single.symptom, SymptomType.nausea);
    expect(calls.single.severity, 3);
    expect(calls.single.loggedAt, now);
    expect(calls.single.note, isNull);
  });

  testWidgets('not kırpılarak gönderilir', (tester) async {
    final calls = await pump(tester);
    await tapText(tester, 'Yorgunluk');
    await tapText(tester, '1');
    await tester.enterText(find.widgetWithText(TextFormField, 'Not'), ' ağır ');
    await tapText(tester, 'Kaydet');
    expect(calls.single.note, 'ağır');
  });

  testWidgets('belirti ve şiddet seçilmeden gönderilmez', (tester) async {
    final calls = await pump(tester);
    await tapText(tester, 'Kaydet');
    expect(calls, isEmpty);
    expect(find.text('Bir belirti seç.'), findsOneWidget);
    expect(find.text('Şiddet seç.'), findsOneWidget);
  });

  testWidgets('not alanı 500 karakterde keser; 500 karakter gönderilir', (
    tester,
  ) async {
    final calls = await pump(tester);
    await tapText(tester, 'Kusma');
    await tapText(tester, '2');
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Not'),
      'a' * 501,
    );
    await tapText(tester, 'Kaydet');
    expect(calls, hasLength(1));
    expect(calls.single.note, hasLength(500));
  });

  testWidgets('gelecekteki zaman gönderilmez', (tester) async {
    final calls = <SymptomInput>[];
    await tester.pumpWidget(
      host(
        SymptomFormView(
          now: now,
          initialLoggedAt: now.add(const Duration(hours: 2)),
          onSubmit: (i) async => calls.add(i),
        ),
      ),
    );
    await tapText(tester, 'Baş ağrısı');
    await tapText(tester, '4');
    await tapText(tester, 'Kaydet');
    expect(calls, isEmpty);
    expect(find.text('Gelecekteki bir zaman seçilemez.'), findsOneWidget);
  });

  testWidgets('seçilen şiddetin etiketi görünür', (tester) async {
    await pump(tester);
    await tapText(tester, '5');
    expect(find.text('Çok şiddetli'), findsOneWidget);
  });

  testWidgets('isSubmitting iken Kaydet çağrılmaz', (tester) async {
    final calls = await pump(tester, isSubmitting: true);
    final button = find.byType(FilledButton);
    // Düğme ilk ekranın altında: kaydırmadan dokunmak düğmeye ulaşmaz.
    await tester.ensureVisible(button);
    await tester.pump();
    expect(tester.widget<FilledButton>(button).onPressed, isNull);
    await tester.tap(button);
    await tester.pump();
    expect(calls, isEmpty);
  });
}
