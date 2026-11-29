import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:yanibasi_app/app/theme.dart';
import 'package:yanibasi_app/core/widgets/big_circle_button.dart';
import 'package:yanibasi_app/core/widgets/date_box.dart';
import 'package:yanibasi_app/core/widgets/severity_bars.dart';
import 'package:yanibasi_app/core/widgets/step_progress.dart';
import 'package:yanibasi_app/core/widgets/value_text.dart';
import 'package:yanibasi_app/core/widgets/week_ring.dart';
import 'package:yanibasi_app/showcase/bilesen_ornekleri.dart';

Widget host(Widget child) => MaterialApp(
  theme: buildAppTheme(),
  home: Scaffold(body: Center(child: child)),
);

void main() {
  setUpAll(() => initializeDateFormatting('tr_TR'));

  group('tickColors (WeekRing boyama mantığı)', () {
    final faint = AppColors.deep.withValues(alpha: 0.16);

    test('0. hafta: hepsi silik', () {
      final c = tickColors(0);
      expect(c, hasLength(40));
      expect(c.every((x) => x == faint), isTrue);
    });

    test('1. hafta: ilk çentik kil, kalanı silik', () {
      final c = tickColors(1);
      expect(c[0], AppColors.clay);
      expect(c.skip(1).every((x) => x == faint), isTrue);
    });

    test('24. hafta: 23 geçmiş çam, 24. kil, 16 silik', () {
      final c = tickColors(24);
      expect(c.take(23).every((x) => x == AppColors.primary), isTrue);
      expect(c[23], AppColors.clay);
      expect(c.skip(24).every((x) => x == faint), isTrue);
      expect(c.skip(24), hasLength(16));
    });

    test('40. hafta: son çentik kil', () {
      final c = tickColors(40);
      expect(c.take(39).every((x) => x == AppColors.primary), isTrue);
      expect(c[39], AppColors.clay);
    });

    test('45. hafta: 40 çentiğin hepsi çam', () {
      expect(tickColors(45).every((x) => x == AppColors.primary), isTrue);
    });
  });

  testWidgets('WeekRing: ortadaki içerik ve erişilebilirlik etiketi', (
    tester,
  ) async {
    await tester.pumpWidget(host(const WeekRing(weeks: 24, child: Text('24'))));
    expect(find.text('24'), findsOneWidget);
    expect(find.bySemanticsLabel('40 haftanın 24. haftası'), findsOneWidget);
    expect(tester.getSize(find.byType(WeekRing)), const Size(228, 228));
  });

  testWidgets('ValueText: değer ve birim', (tester) async {
    await tester.pumpWidget(host(const ValueText('64,2', unit: 'kg')));
    expect(find.textContaining('64,2', findRichText: true), findsOneWidget);
    expect(find.textContaining('kg', findRichText: true), findsOneWidget);
  });

  testWidgets('ValueText: büyük boy da çizilir', (tester) async {
    await tester.pumpWidget(host(const ValueText('112', large: true)));
    expect(find.textContaining('112', findRichText: true), findsOneWidget);
  });

  testWidgets('SeverityBars: 5 çubuk, dolu sayısı seviye kadar', (
    tester,
  ) async {
    await tester.pumpWidget(host(const SeverityBars(level: 3)));
    final bars = tester
        .widgetList<Container>(find.byType(Container))
        .map((c) => (c.decoration! as BoxDecoration).color)
        .toList();
    expect(bars, hasLength(5));
    expect(bars.where((c) => c == AppColors.deep), hasLength(3));
    expect(bars.where((c) => c == AppColors.pebble), hasLength(2));
    expect(find.bySemanticsLabel('Şiddet 3 / 5'), findsOneWidget);
  });

  testWidgets('SeverityBars: koyu zeminde beyaz', (tester) async {
    await tester.pumpWidget(
      host(const SeverityBars(level: 1, onDark: true, semanticLabel: 'Hafif')),
    );
    final bars = tester
        .widgetList<Container>(find.byType(Container))
        .map((c) => (c.decoration! as BoxDecoration).color)
        .toList();
    expect(bars.first, AppColors.white);
    expect(find.bySemanticsLabel('Hafif'), findsOneWidget);
  });

  testWidgets('DateBox: ay büyük harf, gün ve gün adı', (tester) async {
    await tester.pumpWidget(host(DateBox(date: DateTime(2026, 12, 3))));
    expect(find.text('ARA'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('Per'), findsOneWidget);
    expect(tester.getSize(find.byType(DateBox)).width, 56);
  });

  testWidgets('DateBox: dim ayı soluk, compact gün adını gizler', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(DateBox(date: DateTime(2026, 8, 20), dim: true, compact: true)),
    );
    expect(find.text('AĞU'), findsOneWidget);
    expect(find.text('Per'), findsNothing);
    final month = tester.widget<Text>(find.text('AĞU'));
    expect(month.style!.color, AppColors.muted);
  });

  testWidgets('StepProgress: geçerli adım ve etiketler', (tester) async {
    await tester.pumpWidget(
      host(
        const StepProgress(current: 1, labels: ['Hesap', 'Rıza', 'Gebelik']),
      ),
    );
    expect(find.text('Rıza'), findsOneWidget);
    final bars = tester
        .widgetList<Container>(find.byType(Container))
        .map((c) => (c.decoration! as BoxDecoration).color)
        .toList();
    expect(bars, [AppColors.primary, AppColors.primary, AppColors.stone]);
    final current = tester.widget<Text>(find.text('Rıza'));
    expect(current.style!.color, AppColors.primary);
  });

  testWidgets('BigCircleButton: etiket, süre ve dokunma', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      host(
        BigCircleButton(
          label: 'Başlat',
          sublabel: 'Kasılma başladığında dokun',
          timeText: '00:00',
          onPressed: () => taps++,
        ),
      ),
    );
    expect(find.text('Başlat'), findsOneWidget);
    expect(find.text('00:00'), findsOneWidget);
    await tester.tap(find.text('Başlat'));
    expect(taps, 1);
  });

  testWidgets(
    'BigCircleButton: running iken koyu zemin, hareketi azalt sabit',
    (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await tester.pumpWidget(
        host(const BigCircleButton(label: 'Bitir', running: true)),
      );
      final inner = tester
          .widgetList<Container>(find.byType(Container))
          .map((c) => c.decoration)
          .whereType<BoxDecoration>()
          .where((d) => d.color != null)
          .toList();
      expect(inner.single.color, AppColors.deep);
      // Hareketi azalt açık: nabız animasyonu zamanlanmaz, settle biter.
      await tester.pumpAndSettle();
    },
  );

  testWidgets('BigCircleButton: running nabız animasyonu çalışır', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(const BigCircleButton(label: 'Bitir', running: true)),
    );
    await tester.pump(const Duration(milliseconds: 800));
    expect(tester.takeException(), isNull);
  });

  testWidgets('yeni bileşenler 360×640 ve 1.3 ölçekte taşmaz', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(360, 640),
            textScaler: TextScaler.linear(1.3),
          ),
          child: Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const WeekRing(
                    weeks: 24,
                    child: Text(
                      '24',
                      style: TextStyle(fontSize: 84, height: 1),
                    ),
                  ),
                  const StepProgress(
                    current: 0,
                    labels: ['Hesap', 'Rıza', 'Gebelik'],
                  ),
                  Row(
                    children: [
                      DateBox(date: DateTime(2026, 12, 3)),
                      const SizedBox(width: 12),
                      const Expanded(child: ValueText('64,2', unit: 'kg')),
                      const SeverityBars(level: 4),
                    ],
                  ),
                  const BigCircleButton(label: 'Başlat'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('bileşen örnekleri sayfası yeni bileşenlerle çizilir', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 4800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: const Scaffold(body: BilesenOrnekleri()),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.byType(WeekRing), findsOneWidget);
    expect(find.byType(BigCircleButton), findsOneWidget);
  });
}
