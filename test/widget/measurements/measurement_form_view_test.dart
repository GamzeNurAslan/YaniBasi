import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:yanibasi_app/app/theme.dart';
import 'package:yanibasi_app/features/content/domain/disclaimers.dart';
import 'package:yanibasi_app/features/measurements/domain/measurement_input.dart';
import 'package:yanibasi_app/features/measurements/domain/measurement_type.dart';
import 'package:yanibasi_app/features/measurements/presentation/measurement_form_screen.dart';
import 'package:yanibasi_app/features/measurements/presentation/measurement_form_view.dart';

import '../../helpers/finders.dart';

final now = DateTime(2026, 11, 3, 10, 30);

Widget host(MeasurementFormView view) {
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

Finder field(String label) => labeledField(label);

Future<void> enter(WidgetTester tester, String label, String text) async {
  await tester.ensureVisible(field(label));
  await tester.enterText(field(label), text);
}

Future<void> tapText(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text));
  await tester.pumpAndSettle();
  await tester.tap(find.text(text));
  await tester.pump();
}

Future<List<MeasurementInput>> pump(
  WidgetTester tester, {
  MeasurementInput? initial,
  bool isSubmitting = false,
  String? errorMessage,
}) async {
  final calls = <MeasurementInput>[];
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    host(
      MeasurementFormView(
        now: now,
        initial: initial,
        isSubmitting: isSubmitting,
        errorMessage: errorMessage,
        onSubmit: (i) async => calls.add(i),
      ),
    ),
  );
  return calls;
}

void main() {
  group('tür ön seçimi', onSecimTestleri);
  setUpAll(() => initializeDateFormatting('tr_TR'));

  testWidgets('kilo: 65,5 kabul edilir, onSubmit doğru girdiyle çağrılır', (
    tester,
  ) async {
    final calls = await pump(tester);
    await enter(tester, 'Kilo (kg)', '65,5');
    await tapText(tester, 'Kaydet');
    expect(calls, hasLength(1));
    expect(calls.single.type, MeasurementType.weight);
    expect(calls.single.weightKg, 65.5);
    expect(calls.single.measuredAt, now);
    expect(calls.single.note, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('aralık dışı kilo hata verir, gönderilmez', (tester) async {
    final calls = await pump(tester);
    await enter(tester, 'Kilo (kg)', '301');
    await tapText(tester, 'Kaydet');
    expect(
      find.text('Bu değer geçerli bir ölçüm aralığında değil, kontrol et.'),
      findsOneWidget,
    );
    expect(calls, isEmpty);
  });

  testWidgets('boş alan "Bu alanı doldur." gösterir', (tester) async {
    final calls = await pump(tester);
    await tapText(tester, 'Kaydet');
    expect(find.text('Bu alanı doldur.'), findsOneWidget);
    expect(calls, isEmpty);
  });

  testWidgets('tür değişince doğru alanlar görünür', (tester) async {
    await pump(tester);
    expect(field('Kilo (kg)'), findsOneWidget);
    expect(field('Büyük tansiyon (mmHg)'), findsNothing);

    await tapText(tester, 'Tansiyon');
    expect(field('Kilo (kg)'), findsNothing);
    expect(field('Büyük tansiyon (mmHg)'), findsOneWidget);
    expect(field('Küçük tansiyon (mmHg)'), findsOneWidget);
    expect(field('Nabız (atım/dk) - isteğe bağlı'), findsOneWidget);

    await tapText(tester, 'Nabız');
    expect(field('Nabız (atım/dk)'), findsOneWidget);
    expect(field('Büyük tansiyon (mmHg)'), findsNothing);

    await tapText(tester, 'Kan şekeri');
    expect(field('Kan şekeri (mg/dl)'), findsOneWidget);
    expect(find.text('Açlık'), findsOneWidget);
    expect(find.text('Tokluk'), findsOneWidget);
    expect(find.text('Rastgele'), findsOneWidget);
  });

  testWidgets('tansiyon: nabız isteğe bağlı, doğru girdi', (tester) async {
    final calls = await pump(tester);
    await tapText(tester, 'Tansiyon');
    await enter(tester, 'Büyük tansiyon (mmHg)', '120');
    await enter(tester, 'Küçük tansiyon (mmHg)', '80');
    await tapText(tester, 'Kaydet');
    expect(calls, hasLength(1));
    expect(calls.single.type, MeasurementType.bloodPressure);
    expect(calls.single.systolicMmhg, 120);
    expect(calls.single.diastolicMmhg, 80);
    expect(calls.single.pulseBpm, isNull);
  });

  testWidgets('tansiyon: büyük <= küçük reddedilir', (tester) async {
    final calls = await pump(tester);
    await tapText(tester, 'Tansiyon');
    await enter(tester, 'Büyük tansiyon (mmHg)', '80');
    await enter(tester, 'Küçük tansiyon (mmHg)', '80');
    await tapText(tester, 'Kaydet');
    expect(
      find.text('Büyük tansiyon küçük tansiyondan büyük olmalı.'),
      findsOneWidget,
    );
    expect(calls, isEmpty);
  });

  testWidgets('kan şekeri: bağlam seçilmeden gönderilmez', (tester) async {
    final calls = await pump(tester);
    await tapText(tester, 'Kan şekeri');
    await enter(tester, 'Kan şekeri (mg/dl)', '95');
    await tapText(tester, 'Kaydet');
    expect(find.text('Bir seçenek seç.'), findsOneWidget);
    expect(calls, isEmpty);

    await tapText(tester, 'Açlık');
    await tapText(tester, 'Kaydet');
    expect(calls, hasLength(1));
    expect(calls.single.glucoseMgDl, 95);
    expect(calls.single.glucoseContext, GlucoseContext.fasting);
  });

  testWidgets('ondalık tam sayı alanında reddedilir', (tester) async {
    final calls = await pump(tester);
    await tapText(tester, 'Nabız');
    await enter(tester, 'Nabız (atım/dk)', '72,5');
    await tapText(tester, 'Kaydet');
    expect(find.text('Geçerli bir sayı gir.'), findsOneWidget);
    expect(calls, isEmpty);
  });

  testWidgets('dolu not kırpılır, boş not null gider', (tester) async {
    final calls = await pump(tester);
    await enter(tester, 'Kilo (kg)', '70');
    await enter(tester, 'Not', '  iyiyim  ');
    await tapText(tester, 'Kaydet');
    expect(calls.single.note, 'iyiyim');
  });

  testWidgets('gelecekteki zaman hata verir, gönderilmez', (tester) async {
    final calls = await pump(
      tester,
      initial: MeasurementInput(
        type: MeasurementType.weight,
        measuredAt: now.add(const Duration(hours: 1)),
        weightKg: 70,
      ),
    );
    await tapText(tester, 'Kaydet');
    expect(find.text('Gelecekteki bir zaman seçilemez.'), findsOneWidget);
    expect(calls, isEmpty);
  });

  testWidgets('düzenleme: alanlar dolu, tür kilitli', (tester) async {
    await pump(
      tester,
      initial: MeasurementInput(
        type: MeasurementType.weight,
        measuredAt: DateTime(2026, 11, 2, 8),
        weightKg: 72.5,
      ),
    );
    expect(find.text('72,5'), findsOneWidget);
    await tapText(tester, 'Tansiyon');
    expect(field('Kilo (kg)'), findsOneWidget);
    expect(field('Büyük tansiyon (mmHg)'), findsNothing);
  });

  testWidgets('isSubmitting: buton devre dışı; errorMessage görünür', (
    tester,
  ) async {
    final calls = await pump(
      tester,
      isSubmitting: true,
      errorMessage: 'Bir sorun oluştu.',
    );
    expect(find.text('Bir sorun oluştu.'), findsOneWidget);
    await enter(tester, 'Kilo (kg)', '70');
    await tester.ensureVisible(find.byType(FilledButton));
    await tester.tap(find.byType(FilledButton), warnIfMissed: false);
    await tester.pump();
    expect(calls, isEmpty);
  });

  testWidgets('sorumluluk notu görünür, yorum metni yok', (tester) async {
    await pump(tester);
    await tester.ensureVisible(find.text(Disclaimers.measurements));
    expect(find.text(Disclaimers.measurements), findsOneWidget);
    for (final word in ['yüksek', 'düşük', 'normal']) {
      expect(find.textContaining(word), findsNothing);
    }
  });

  test('görünüm Riverpod ve Supabase import etmez', () {
    final source = File(
      'lib/features/measurements/presentation/measurement_form_view.dart',
    ).readAsStringSync();
    expect(source.contains('flutter_riverpod'), isFalse);
    expect(source.contains('supabase_flutter'), isFalse);
  });
}

void onSecimTestleri() {
  testWidgets('YT7: initialType tansiyon gelirse form tansiyonla açılır', (
    tester,
  ) async {
    await initializeDateFormatting('tr_TR');
    await tester.pumpWidget(
      host(
        MeasurementFormView(
          now: DateTime(2026, 11, 29, 10),
          initialType: MeasurementType.bloodPressure,
          onSubmit: (_) async {},
        ),
      ),
    );
    expect(field('Büyük tansiyon (mmHg)'), findsOneWidget);
    expect(field('Kilo (kg)'), findsNothing);
  });

  test('YT7: ?tur= değeri türe çevrilir, bilinmeyen değer null', () {
    expect(
      MeasurementFormScreen.typeFromQuery('blood_glucose'),
      MeasurementType.bloodGlucose,
    );
    expect(MeasurementFormScreen.typeFromQuery('xyz'), isNull);
    expect(MeasurementFormScreen.typeFromQuery(null), isNull);
  });
}
