import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/app/theme.dart';
import 'package:yanibasi_app/features/measurements/domain/measurement_type.dart';
import 'package:yanibasi_app/features/report/domain/report_data.dart';
import 'package:yanibasi_app/features/report/presentation/report_options_view.dart';

final today = DateTime(2026, 11, 17);

Widget host(List<ReportOptions> calls, {DateTime? pregnancyStart}) {
  return MaterialApp(
    theme: buildAppTheme(),
    home: MediaQuery(
      data: const MediaQueryData(
        size: Size(360, 3000),
        textScaler: TextScaler.linear(1.3),
      ),
      child: ReportOptionsView(
        today: today,
        pregnancyStart: pregnancyStart,
        onPreview: calls.add,
      ),
    ),
  );
}

Finder preview() => find.widgetWithText(FilledButton, 'Önizle');

void main() {
  group('doğum planı', dogumPlaniTestleri);
  setUp(() {
    final b = TestWidgetsFlutterBinding.ensureInitialized();
    b.platformDispatcher.views.first.physicalSize = const Size(360, 3000);
    b.platformDispatcher.views.first.devicePixelRatio = 1;
  });
  testWidgets('YT9: başlık ve dönem yardım metni', (tester) async {
    await tester.pumpWidget(host([]));
    expect(find.text('Doktoruna götür'), findsOneWidget);
    expect(find.text('18 Ekim – 17 Kasım 2026'), findsOneWidget);
  });

  tearDown(() {
    final b = TestWidgetsFlutterBinding.ensureInitialized();
    b.platformDispatcher.views.first.resetPhysicalSize();
    b.platformDispatcher.views.first.resetDevicePixelRatio();
  });

  testWidgets('varsayılan seçim son 30 gün ve her şey açık', (tester) async {
    final calls = <ReportOptions>[];
    await tester.pumpWidget(host(calls));
    await tester.tap(preview());
    expect(calls, hasLength(1));
    final o = calls.single;
    expect(o.from, DateTime(2026, 10, 18));
    expect(o.to, DateTime(2026, 11, 17, 23, 59, 59, 999));
    expect(o.types, MeasurementType.values.toSet());
    expect(o.includeAppointments, isTrue);
    expect(o.includeQuestions, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('gebelik başından beri ön ayarı', (tester) async {
    final calls = <ReportOptions>[];
    await tester.pumpWidget(
      host(calls, pregnancyStart: DateTime(2026, 3, 2, 14)),
    );
    await tester.tap(find.text('Gebelik başından beri'));
    await tester.pump();
    await tester.tap(preview());
    expect(calls.single.from, DateTime(2026, 3, 2));
  });

  testWidgets('başlangıç yoksa ön ayar görünmez', (tester) async {
    await tester.pumpWidget(host([]));
    expect(find.text('Gebelik başından beri'), findsNothing);
  });

  testWidgets('tür seçimi yansır', (tester) async {
    final calls = <ReportOptions>[];
    await tester.pumpWidget(host(calls));
    await tester.tap(find.text('Kilo'));
    await tester.tap(find.text('Nabız'));
    await tester.pump();
    await tester.tap(preview());
    expect(calls.single.types, {
      MeasurementType.bloodPressure,
      MeasurementType.bloodGlucose,
    });
  });

  testWidgets('tür yok ve randevu kapalıyken önizle pasif', (tester) async {
    await tester.pumpWidget(host([]));
    for (final t in MeasurementType.values) {
      await tester.tap(find.text(t.label));
    }
    await tester.pump();
    await tester.tap(find.text('Randevuları ekle'));
    await tester.pump();
    expect(tester.widget<FilledButton>(preview()).onPressed, isNull);
    await tester.tap(find.text('Randevuları ekle'));
    await tester.pump();
    expect(tester.widget<FilledButton>(preview()).onPressed, isNotNull);
  });

  testWidgets('randevu kapalıyken soru anahtarı pasif ve false döner', (
    tester,
  ) async {
    final calls = <ReportOptions>[];
    await tester.pumpWidget(host(calls));
    await tester.tap(find.text('Randevuları ekle'));
    await tester.pump();
    final tile = tester.widget<SwitchListTile>(
      find.widgetWithText(SwitchListTile, 'Soruları ve notları ekle'),
    );
    expect(tile.onChanged, isNull);
    await tester.tap(preview());
    expect(calls.single.includeAppointments, isFalse);
    expect(calls.single.includeQuestions, isFalse);
  });

  testWidgets('gizlilik metni görünür', (tester) async {
    await tester.pumpWidget(host([]));
    await tester.scrollUntilVisible(
      find.textContaining('Rapor yalnızca bu telefonda oluşturulur.'),
      200,
    );
    expect(
      find.textContaining('Paylaşıp paylaşmamaya sen karar verirsin.'),
      findsOneWidget,
    );
  });
}

void dogumPlaniTestleri() {
  Widget hostWith(List<ReportOptions> calls, {int? count, bool def = false}) =>
      MaterialApp(
        theme: buildAppTheme(),
        home: ReportOptionsView(
          today: today,
          onPreview: calls.add,
          birthPlanCount: count,
          birthPlanDefault: def,
        ),
      );

  testWidgets('YT6.3: plan yüklenmediyse anahtar yok', (tester) async {
    await tester.pumpWidget(hostWith([]));
    expect(find.text('Doğum planı'), findsNothing);
  });

  testWidgets('YT6.3: plan boşken anahtar pasif ve "Henüz tercih yok"', (
    tester,
  ) async {
    await tester.pumpWidget(hostWith([], count: 0, def: true));
    expect(find.text('Henüz tercih yok'), findsOneWidget);
    final tile = tester.widget<SwitchListTile>(
      find.widgetWithText(SwitchListTile, 'Doğum planı'),
    );
    expect(tile.onChanged, isNull);
    expect(tile.value, isFalse);
  });

  testWidgets('YT6.3: "Doktor raporuna ekle" açıksa varsayılan açık, '
      'seçenek önizlemeye gider', (tester) async {
    final calls = <ReportOptions>[];
    await tester.pumpWidget(hostWith(calls, count: 3, def: true));
    expect(find.text('3 tercih'), findsOneWidget);
    await tester.tap(preview());
    expect(calls.single.includeBirthPlan, isTrue);

    await tester.tap(find.text('Doğum planı'));
    await tester.pump();
    await tester.tap(preview());
    expect(calls.last.includeBirthPlan, isFalse);
  });
}
