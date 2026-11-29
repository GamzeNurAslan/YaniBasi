import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:yanibasi_app/app/theme.dart';
import 'package:yanibasi_app/core/widgets/week_ring.dart';
import 'package:yanibasi_app/features/content/domain/disclaimers.dart';
import 'package:yanibasi_app/features/pregnancy/domain/gestational_age.dart';
import 'package:yanibasi_app/features/pregnancy/presentation/pregnancy_progress_card.dart';

final _today = DateTime(2026, 11, 1);

GestationalAge ageOf(int gaDays, {bool fromLmp = false}) {
  if (fromLmp) {
    return calculateGestationalAge(
      lmpDate: _today.subtract(Duration(days: gaDays)),
      today: _today,
    );
  }
  return calculateGestationalAge(
    doctorDueDate: DateTime(2026, 11, 1 + 280 - gaDays),
    today: _today,
  );
}

int ringWeeks(WidgetTester tester) =>
    tester.widget<WeekRing>(find.byType(WeekRing)).weeks;

Future<void> pumpCard(
  WidgetTester tester,
  GestationalAge age, {
  double scale = 1.0,
  VoidCallback? onOpenCalendar,
}) async {
  await initializeDateFormatting('tr_TR');
  await tester.pumpWidget(
    MaterialApp(
      theme: buildAppTheme(),
      home: MediaQuery(
        data: MediaQueryData(
          size: const Size(360, 800),
          textScaler: TextScaler.linear(scale),
        ),
        child: Scaffold(
          body: SingleChildScrollView(
            child: PregnancyProgressCard(
              age: age,
              onOpenCalendar: onOpenCalendar,
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('0+0: gebelik başlangıcı', (tester) async {
    await pumpCard(tester, ageOf(0));
    expect(find.text('0'), findsOneWidget);
    expect(find.text('hafta · 0 gün'), findsOneWidget);
    expect(find.text('1. trimester'), findsOneWidget);
    expect(find.text('280 gün'), findsOneWidget);
    expect(ringWeeks(tester), 0);
  });

  testWidgets('24+3: hafta, trimester, kalan gün, TDT ve kaynak', (
    tester,
  ) async {
    // gaDays 171 → TDT 109 gün sonra = 18 Şubat 2027
    await pumpCard(tester, ageOf(171));
    expect(find.text('24'), findsOneWidget);
    expect(find.text('hafta · 3 gün'), findsOneWidget);
    expect(find.text('BU HAFTA'), findsOneWidget);
    expect(find.text('2. trimester'), findsOneWidget);
    expect(find.text('Kalan'), findsOneWidget);
    expect(find.text('109 gün'), findsOneWidget);
    expect(find.text('Tahmini doğum'), findsOneWidget);
    expect(find.text('18 Şubat 2027'), findsOneWidget);
    expect(find.text('doktorunun verdiği tarih'), findsOneWidget);
    expect(find.text(Disclaimers.estimate), findsOneWidget);
    expect(ringWeeks(tester), 24);
  });

  testWidgets('SAT kaynağı metni', (tester) async {
    await pumpCard(tester, ageOf(100, fromLmp: true));
    expect(find.text('son adet tarihine göre'), findsOneWidget);
    expect(find.text('2. trimester'), findsOneWidget);
  });

  testWidgets('TDT günü: Kalan "Bugün", "0 gün" yok', (tester) async {
    await pumpCard(tester, ageOf(280));
    expect(find.text('40'), findsOneWidget);
    expect(find.text('Bugün'), findsOneWidget);
    expect(find.text('0 gün'), findsNothing);
  });

  testWidgets('TDT+3: geçmiş gün metni, negatif sayaç yok', (tester) async {
    await pumpCard(tester, ageOf(283));
    expect(find.text('hafta · 3 gün'), findsOneWidget);
    expect(find.text('3 gün önce'), findsOneWidget);
    expect(find.textContaining('-'), findsNothing);
  });

  testWidgets('gaDays 300: durum metni ve uyarı kutusu', (tester) async {
    await pumpCard(tester, ageOf(300));
    expect(find.text('haftayı geçti'), findsOneWidget);
    expect(find.textContaining('hafta ·'), findsNothing);
    expect(
      find.text(
        'Tahmini doğum tarihi geçti. Bilgilerini güncelle ya da gebelik takibini sonlandır.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('gaDays 294: hâlâ hafta sayısı, uyarı kutusu yok', (
    tester,
  ) async {
    await pumpCard(tester, ageOf(294));
    expect(find.text('42'), findsOneWidget);
    expect(find.text('hafta · 0 gün'), findsOneWidget);
    expect(find.textContaining('Bilgilerini güncelle'), findsNothing);
  });

  testWidgets('gebelik başlamadıysa 0 hafta 0 gün, halka 0', (tester) async {
    await pumpCard(tester, ageOf(-5));
    expect(find.text('0'), findsOneWidget);
    expect(find.text('hafta · 0 gün'), findsOneWidget);
    expect(ringWeeks(tester), 0);
  });

  testWidgets('Semantics etiketi ilerlemeyi söyler', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpCard(tester, ageOf(171));
    expect(
      find.bySemanticsLabel(RegExp('Gebelik ilerlemesi.*24 hafta 3 gün')),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('callback null ise Takvim yok, verilince çalışır', (
    tester,
  ) async {
    await pumpCard(tester, ageOf(171));
    expect(find.text('Takvim'), findsNothing);

    var calendar = 0;
    await pumpCard(tester, ageOf(171), onOpenCalendar: () => calendar++);
    await tester.tap(find.text('Takvim'));
    expect(calendar, 1);
  });

  testWidgets('1,3 yazı ölçeğinde taşma yok', (tester) async {
    await pumpCard(tester, ageOf(300), scale: 1.3, onOpenCalendar: () {});
    expect(tester.takeException(), isNull);
  });

  testWidgets('360 dp genişlikte 24. hafta taşmaz', (tester) async {
    await pumpCard(tester, ageOf(171), scale: 1.3, onOpenCalendar: () {});
    expect(tester.takeException(), isNull);
  });
}
