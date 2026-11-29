import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/app/theme.dart';
import 'package:yanibasi_app/features/tools/presentation/breathing_view.dart';
import 'package:yanibasi_app/features/tools/presentation/contraction_timer_view.dart';
import 'package:yanibasi_app/features/tools/presentation/kick_counter_view.dart';
import 'package:yanibasi_app/features/tools/presentation/tools_screen.dart';

Widget host(Widget child, {double scale = 1}) => MaterialApp(
  theme: buildAppTheme(),
  builder: (context, c) => MediaQuery(
    data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
    child: c!,
  ),
  home: Scaffold(body: child),
);

void main() {
  testWidgets('araçlar listesi üç aracı gösterir ve dokununca rota verir', (
    tester,
  ) async {
    final opened = <String>[];
    await tester.pumpWidget(host(ToolsView(onOpen: opened.add)));
    expect(find.text('Kasılma zamanlayıcı'), findsOneWidget);
    expect(find.text('Tekme sayacı'), findsOneWidget);
    expect(find.text('Nefes egzersizi'), findsOneWidget);
    await tester.tap(find.text('Tekme sayacı'));
    expect(opened, ['tekme']);
  });

  testWidgets('kasılma: başlat, bitir, kayıt ve not görünür', (tester) async {
    var now = DateTime(2026, 11, 29, 10);
    await tester.pumpWidget(host(ContractionTimerView(now: () => now)));
    expect(find.text('Kasılma başladı'), findsOneWidget);
    expect(find.text(ContractionTimerView.note), findsOneWidget);

    await tester.tap(find.text('Kasılma başladı'));
    await tester.pump();
    expect(find.text('Kasılma sürüyor'), findsOneWidget);
    now = now.add(const Duration(seconds: 40));
    await tester.tap(find.text('Kasılma bitti'));
    await tester.pump();
    expect(find.text('1. kasılma · 40 sn'), findsOneWidget);
    expect(find.text('İlk kasılma'), findsOneWidget);

    now = now.add(const Duration(minutes: 4));
    await tester.tap(find.text('Kasılma başladı'));
    await tester.pump();
    now = now.add(const Duration(seconds: 30));
    await tester.tap(find.text('Kasılma bitti'));
    await tester.pump();
    expect(find.text('2. kasılma · 30 sn'), findsOneWidget);
    expect(find.text('Öncekinden 4:40 sonra başladı'), findsOneWidget);

    await tester.tap(find.text('Sıfırla'));
    await tester.pump();
    expect(find.textContaining('. kasılma ·'), findsNothing);
  });

  testWidgets('tekme: sayar, geri alır, sıfırlar', (tester) async {
    var now = DateTime(2026, 11, 29, 10);
    await tester.pumpWidget(host(KickCounterView(now: () => now)));
    expect(find.text('İlk tekmede süre başlar'), findsOneWidget);
    expect(find.text(KickCounterView.note), findsOneWidget);

    await tester.tap(find.text('Tekme'));
    await tester.pumpAndSettle();
    now = now.add(const Duration(seconds: 75));
    await tester.tap(find.text('Tekme'));
    await tester.pumpAndSettle();
    expect(find.text('2'), findsOneWidget);
    expect(find.text('Süre: 01:15'), findsOneWidget);
    // YT6.1: zaman şeridi iki tekmeyi gösterir.
    expect(find.bySemanticsLabel('Zaman şeridi, 2 tekme'), findsOneWidget);
    expect(find.text('Son tekme 00:00 önce'), findsOneWidget);

    await tester.tap(find.text('Geri al'));
    await tester.pumpAndSettle();
    expect(find.text('1'), findsOneWidget);

    await tester.tap(find.text('Sıfırla'));
    await tester.pumpAndSettle();
    expect(find.text('0'), findsOneWidget);
    expect(find.text('İlk tekmede süre başlar'), findsOneWidget);
  });

  testWidgets('nefes: başlayınca aşama yazısı görünür, durdurunca Hazır', (
    tester,
  ) async {
    await tester.pumpWidget(host(const BreathingView()));
    expect(find.text('Hazır'), findsOneWidget);
    await tester.tap(find.text('Başla'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Nefes al'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    expect(find.text('Tut'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    expect(find.text('Nefes ver'), findsOneWidget);
    await tester.tap(find.text('Durdur'));
    await tester.pump();
    expect(find.text('Hazır'), findsOneWidget);
  });

  testWidgets('1.3 yazı ölçeğinde 360x640 taşma yok', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    for (final view in <Widget>[
      ToolsView(onOpen: (_) {}),
      ContractionTimerView(now: DateTime.now),
      KickCounterView(now: DateTime.now),
      const BreathingView(),
    ]) {
      await tester.pumpWidget(host(view, scale: 1.3));
      expect(tester.takeException(), isNull);
    }
  });
}
