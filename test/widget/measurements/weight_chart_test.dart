import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:yanibasi_app/app/theme.dart';
import 'package:yanibasi_app/features/measurements/domain/measurement_series.dart';
import 'package:yanibasi_app/features/measurements/presentation/weight_chart.dart';

Widget host(Widget child) {
  return MaterialApp(
    theme: buildAppTheme(),
    locale: const Locale('tr', 'TR'),
    supportedLocales: const [Locale('tr', 'TR')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    home: Scaffold(body: child),
  );
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('tr_TR');
  });

  testWidgets('boş ölçümde açıklama görünür', (tester) async {
    await tester.pumpWidget(host(const WeightChart(points: <WeightPoint>[])));

    expect(find.text('Grafik için kilo ölçümü ekle.'), findsOneWidget);
  });

  testWidgets('tek ölçümde grafik ve açıklama görünür', (tester) async {
    await tester.pumpWidget(
      host(WeightChart(points: [WeightPoint(DateTime(2026, 11, 1, 9), 72.5)])),
    );

    expect(find.byType(LineChart), findsOneWidget);
    expect(find.text('Grafik için en az iki ölçüm gerekli.'), findsOneWidget);
  });

  testWidgets('üç ölçümde çizgi grafik görünür', (tester) async {
    await tester.pumpWidget(
      host(
        WeightChart(
          points: [
            WeightPoint(DateTime(2026, 11, 1, 9), 72.5),
            WeightPoint(DateTime(2026, 11, 5, 9), 73.0),
            WeightPoint(DateTime(2026, 11, 10, 9), 73.8),
          ],
        ),
      ),
    );

    expect(find.byType(LineChart), findsOneWidget);
    expect(find.text('Grafik için en az iki ölçüm gerekli.'), findsNothing);
  });
}
