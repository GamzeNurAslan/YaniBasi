import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:yanibasi_app/app/theme.dart';
import 'package:yanibasi_app/features/home/presentation/home_view.dart';

// 29 Kasım 2026 Pazar, 09:30.
final _now = DateTime(2026, 11, 29, 9, 30);

Widget host(HomeView view, {double scale = 1.3, Size? size}) {
  return MaterialApp(
    theme: buildAppTheme(),
    home: MediaQuery(
      data: MediaQueryData(
        size: size ?? const Size(360, 640),
        textScaler: TextScaler.linear(scale),
      ),
      child: Scaffold(body: view),
    ),
  );
}

void main() {
  setUpAll(() => initializeDateFormatting('tr_TR'));

  testWidgets('tarih satırı büyük harfle, selamlama saate göre + ad', (
    tester,
  ) async {
    await tester.pumpWidget(host(HomeView(now: _now, displayName: 'Ayşe')));
    expect(find.text('PAZAR, 29 KASIM'), findsOneWidget);
    expect(find.text('Günaydın, Ayşe'), findsOneWidget);
  });

  testWidgets('ad yoksa yalnızca selamlama', (tester) async {
    await tester.pumpWidget(host(HomeView(now: _now)));
    expect(find.text('Günaydın'), findsOneWidget);
  });

  testWidgets('profil kısayolunda baş harf; dokununca callback', (
    tester,
  ) async {
    var opened = 0;
    await tester.pumpWidget(
      host(
        HomeView(now: _now, displayName: 'ayşe', onOpenProfile: () => opened++),
      ),
    );
    expect(find.text('A'), findsOneWidget);
    await tester.tap(find.text('A'));
    expect(opened, 1);
  });

  testWidgets('null bölümler gösterilmez, verilenler gösterilir', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(HomeView(now: _now, pregnancySection: const Text('Gebelik bölümü'))),
    );
    expect(find.text('Gebelik bölümü'), findsOneWidget);
    expect(find.text('Randevu bölümü'), findsNothing);
  });

  testWidgets('bölüm sırası: gebelik, randevu, haftalık içerik, kayıt ekle', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        HomeView(
          now: _now,
          pregnancySection: const Text('G'),
          appointmentSection: const Text('R'),
          weeklyContentSection: const Text('H'),
        ),
        size: const Size(360, 2400),
      ),
    );
    double top(String t) => tester.getTopLeft(find.text(t)).dy;
    expect(top('G'), lessThan(top('R')));
    expect(top('R'), lessThan(top('H')));
    expect(top('H'), lessThan(top('Kayıt ekle')));
  });

  testWidgets('kayıt ekle: dört düğme ve callback\'ler', (tester) async {
    final taps = <String>[];
    await tester.pumpWidget(
      host(
        HomeView(
          now: _now,
          onAddWeight: () => taps.add('kilo'),
          onAddPressure: () => taps.add('tansiyon'),
          onAddSymptom: () => taps.add('belirti'),
          onAddQuestion: () => taps.add('soru'),
        ),
        scale: 1.0,
        size: const Size(360, 800),
      ),
    );
    for (final label in ['Kilo', 'Tansiyon', 'Belirti', 'Soru']) {
      await tester.ensureVisible(find.text(label));
      await tester.tap(find.text(label));
    }
    expect(taps, ['kilo', 'tansiyon', 'belirti', 'soru']);
  });

  testWidgets('360×640 ve 1.3 ölçekte taşma yok', (tester) async {
    await tester.pumpWidget(
      host(
        HomeView(
          now: _now,
          displayName: 'Ayşe Nur Yılmaz',
          pregnancySection: const SizedBox(height: 300),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });
}
