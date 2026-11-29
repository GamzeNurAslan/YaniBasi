import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:yanibasi_app/app/theme.dart';
import 'package:yanibasi_app/features/pregnancy/presentation/pregnancy_calendar_view.dart';

Future<void> pumpView(
  WidgetTester tester, {
  required int currentWeek,
  void Function(int week)? onOpenWeek,
  double scale = 1.0,
}) {
  tester.view.physicalSize = const Size(360, 3000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  return tester.pumpWidget(
    MaterialApp(
      theme: buildAppTheme(),
      home: MediaQuery(
        data: MediaQueryData(
          size: const Size(360, 3000),
          textScaler: TextScaler.linear(scale),
        ),
        child: Scaffold(
          body: PregnancyCalendarView(
            currentWeek: currentWeek,
            onOpenWeek: onOpenWeek ?? (_) {},
          ),
        ),
      ),
    ),
  );
}

void main() {
  group('yeni tasarım', yeniTasarimTestleri);
  testWidgets('trimester başlıkları ve 1–40. haftalar görünür', (tester) async {
    await pumpView(tester, currentWeek: 24);

    expect(find.text('1. trimester'), findsOneWidget);
    expect(find.text('2. trimester'), findsOneWidget);
    expect(find.text('3. trimester'), findsOneWidget);
    expect(find.text('40'), findsOneWidget);
    expect(find.text('41'), findsNothing);
    expect(find.text('0'), findsNothing);
  });

  testWidgets('currentWeek 24: yalnızca 24 "Bu hafta" etiketli', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpView(tester, currentWeek: 24);

    expect(find.bySemanticsLabel('24. hafta, Bu hafta'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Bu hafta')), findsOneWidget);
    expect(find.bySemanticsLabel('23. hafta'), findsOneWidget);

    final current = tester.widget<Text>(find.text('24'));
    final past = tester.widget<Text>(find.text('23'));
    expect(current.style?.fontWeight, FontWeight.w700);
    expect(past.style?.fontWeight, isNot(FontWeight.w700));
    handle.dispose();
  });

  testWidgets('dokunma onOpenWeek çağırır', (tester) async {
    final opened = <int>[];
    await pumpView(tester, currentWeek: 24, onOpenWeek: opened.add);

    await tester.tap(find.text('24'));
    await tester.tap(find.text('5'));
    expect(opened, [24, 5]);
  });

  testWidgets('trimester sınırı: 13 birinci, 14 ikinci trimesterde', (
    tester,
  ) async {
    await pumpView(tester, currentWeek: 0);
    final t2 = tester.getTopLeft(find.text('2. trimester')).dy;
    expect(tester.getTopLeft(find.text('13')).dy, lessThan(t2));
    expect(tester.getTopLeft(find.text('14')).dy, greaterThan(t2));
  });

  for (final week in [0, 41, 45]) {
    testWidgets('currentWeek $week: hiçbir kare vurgulu değil', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpView(tester, currentWeek: week);
      expect(find.bySemanticsLabel(RegExp('Bu hafta')), findsNothing);
      handle.dispose();
    });
  }

  testWidgets('1,3 yazı ölçeğinde taşma yok', (tester) async {
    await pumpView(tester, currentWeek: 24, scale: 1.3);
    expect(tester.takeException(), isNull);
  });
}

Future<void> pumpFull(WidgetTester tester, {void Function(int)? onOpenWeek}) {
  tester.view.physicalSize = const Size(360, 3000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  return tester.pumpWidget(
    MaterialApp(
      theme: buildAppTheme(),
      home: Scaffold(
        body: PregnancyCalendarView(
          currentWeek: 24,
          currentDays: 3,
          start: DateTime(2026, 6, 11),
          edd: DateTime(2027, 3, 18),
          appointmentWeeks: const {26},
          upcoming: [
            (week: 26, title: 'Kontrol', at: DateTime(2026, 12, 12, 10, 30)),
          ],
          onOpenWeek: onOpenWeek ?? (_) {},
        ),
      ),
    ),
  );
}

void yeniTasarimTestleri() {
  setUpAll(() => initializeDateFormatting('tr_TR'));

  testWidgets('özet kartı hafta, gün ve tahmini doğumu gösterir', (
    tester,
  ) async {
    await pumpFull(tester);
    expect(find.text('BUGÜN'), findsOneWidget);
    expect(find.textContaining('24. hafta'), findsWidgets);
    expect(find.textContaining('3 gün'), findsOneWidget);
    expect(find.text('Tahmini 18 Mar 2027'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
  });

  testWidgets('randevulu hafta "randevu var" diye okunur', (tester) async {
    await pumpFull(tester);
    expect(find.bySemanticsLabel('26. hafta, randevu var'), findsOneWidget);
    expect(find.bySemanticsLabel('25. hafta'), findsOneWidget);
  });

  testWidgets('"Sırada" randevuyu ve tahmini doğumu listeler', (tester) async {
    int? opened;
    await pumpFull(tester, onOpenWeek: (w) => opened = w);
    expect(find.text('Sırada'), findsOneWidget);
    expect(find.text('Kontrol'), findsOneWidget);
    expect(find.text('Tahmini doğum'), findsWidgets);
    await tester.tap(find.text('Kontrol'));
    expect(opened, 26);
  });

  testWidgets('tarih verilmezse özet ve "Sırada" görünmez', (tester) async {
    await pumpView(tester, currentWeek: 24);
    expect(find.text('BUGÜN'), findsNothing);
    expect(find.text('Sırada'), findsNothing);
  });
}
