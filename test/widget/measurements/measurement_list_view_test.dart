import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:yanibasi_app/app/theme.dart';
import 'package:yanibasi_app/features/content/domain/disclaimers.dart';
import 'package:yanibasi_app/features/measurements/domain/measurement.dart';
import 'package:yanibasi_app/features/measurements/domain/measurement_series.dart';
import 'package:yanibasi_app/features/measurements/domain/measurement_type.dart';
import 'package:yanibasi_app/features/measurements/presentation/measurement_list_view.dart';

Widget host(Widget child) {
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
      child: Scaffold(body: child),
    ),
  );
}

Measurement measurement({
  required String id,
  required MeasurementType type,
  double? weightKg,
  int? systolicMmhg,
  int? diastolicMmhg,
  int? pulseBpm,
  int? glucoseMgDl,
  GlucoseContext? glucoseContext,
}) {
  return Measurement(
    id: id,
    pregnancyId: 'pregnancy-1',
    type: type,
    measuredAt: DateTime(2026, 11, 12, 9, 30),
    weightKg: weightKg,
    systolicMmhg: systolicMmhg,
    diastolicMmhg: diastolicMmhg,
    pulseBpm: pulseBpm,
    glucoseMgDl: glucoseMgDl,
    glucoseContext: glucoseContext,
  );
}

MeasurementListView view({
  List<Measurement> items = const [],
  MeasurementType? selectedType,
  MeasurementRange selectedRange = MeasurementRange.last7Days,
  void Function(MeasurementType?)? onTypeChanged,
  void Function(MeasurementRange)? onRangeChanged,
  VoidCallback? onAdd,
  void Function(Measurement)? onEdit,
  Future<void> Function(Measurement)? onDelete,
}) {
  return MeasurementListView(
    items: items,
    selectedType: selectedType,
    selectedRange: selectedRange,
    onTypeChanged: onTypeChanged ?? (_) {},
    onRangeChanged: onRangeChanged ?? (_) {},
    onAdd: onAdd ?? () {},
    onEdit: onEdit ?? (_) {},
    onDelete: onDelete ?? (_) async {},
  );
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting('tr_TR');
  });

  testWidgets('boş durum, ekleme eylemi ve sorumluluk notu görünür', (
    tester,
  ) async {
    var addCalls = 0;

    // Varsayılan filtre (bütün türler, son 30 gün): ilk kullanım metni.
    await tester.pumpWidget(
      host(
        view(
          selectedRange: MeasurementRange.last30Days,
          onAdd: () => addCalls++,
        ),
      ),
    );

    expect(
      find.text(
        'Henüz ölçüm eklemedin. İlk ölçümünü eklemek için + düğmesine dokun.',
      ),
      findsOneWidget,
    );
    expect(find.text(Disclaimers.measurements), findsOneWidget);
    expect(find.byTooltip('Ölçüm ekle'), findsOneWidget);

    await tester.tap(find.byTooltip('Ölçüm ekle'));
    expect(addCalls, 1);
  });

  testWidgets('filtre seçiliyken boş: "Bu aralıkta ölçüm yok." (GC6.1)', (
    tester,
  ) async {
    await tester.pumpWidget(host(view(selectedType: MeasurementType.pulse)));
    expect(find.text('Bu aralıkta ölçüm yok.'), findsOneWidget);
    expect(find.textContaining('Henüz ölçüm eklemedin'), findsNothing);

    await tester.pumpWidget(
      host(view(selectedRange: MeasurementRange.sincePregnancyStart)),
    );
    expect(find.text('Bu aralıkta ölçüm yok.'), findsOneWidget);
  });

  testWidgets('tür ve aralık çipleri doğru callback çağırır', (tester) async {
    MeasurementType? selectedType;
    MeasurementRange? selectedRange;

    await tester.pumpWidget(
      host(
        view(
          onTypeChanged: (value) => selectedType = value,
          onRangeChanged: (value) => selectedRange = value,
        ),
      ),
    );

    await tester.tap(find.widgetWithText(ChoiceChip, 'Nabız'));
    expect(selectedType, MeasurementType.pulse);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Son 30 gün'));
    expect(selectedRange, MeasurementRange.last30Days);
  });

  testWidgets('dört ölçüm türü yorumsuz metinle listelenir', (tester) async {
    final items = [
      measurement(id: 'weight', type: MeasurementType.weight, weightKg: 72.5),
      measurement(
        id: 'pressure',
        type: MeasurementType.bloodPressure,
        systolicMmhg: 120,
        diastolicMmhg: 80,
        pulseBpm: 72,
      ),
      measurement(id: 'pulse', type: MeasurementType.pulse, pulseBpm: 70),
      measurement(
        id: 'glucose',
        type: MeasurementType.bloodGlucose,
        glucoseMgDl: 95,
        glucoseContext: GlucoseContext.fasting,
      ),
    ];

    await tester.pumpWidget(host(view(items: items)));

    expect(find.text('72,5 kg'), findsOneWidget);
    expect(find.text('120/80 mmHg · nabız 72'), findsOneWidget);
    expect(find.text('70 atım/dk'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('95 mg/dl · açlık'),
      200,
      scrollable: find.byType(Scrollable).last,
    );

    expect(find.text('95 mg/dl · açlık'), findsOneWidget);

    for (final word in ['yüksek', 'düşük', 'normal']) {
      expect(find.textContaining(word), findsNothing);
    }
  });

  testWidgets('silme onayında Vazgeç seçilirse onDelete çağrılmaz', (
    tester,
  ) async {
    final deleted = <Measurement>[];
    final item = measurement(
      id: 'weight',
      type: MeasurementType.weight,
      weightKg: 72.5,
    );

    await tester.pumpWidget(
      host(view(items: [item], onDelete: (value) async => deleted.add(value))),
    );

    await tester.tap(find.byTooltip('İşlemler'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Sil'));
    await tester.pumpAndSettle();

    expect(find.text('Bu ölçümü silmek istiyor musun?'), findsOneWidget);

    await tester.tap(find.text('Vazgeç'));
    await tester.pumpAndSettle();

    expect(deleted, isEmpty);
  });

  testWidgets('YT7: kayıtlar güne göre gruplu (Bugün, Dün, tarih)', (
    tester,
  ) async {
    Measurement at(String id, DateTime t) => Measurement(
      id: id,
      pregnancyId: 'p',
      type: MeasurementType.pulse,
      measuredAt: t,
      pulseBpm: 70,
    );
    await tester.pumpWidget(
      host(
        MeasurementListView(
          items: [
            at('a', DateTime(2026, 11, 29, 9)),
            at('b', DateTime(2026, 11, 28, 21)),
            at('c', DateTime(2026, 11, 26, 19)),
          ],
          selectedType: null,
          selectedRange: MeasurementRange.last30Days,
          onTypeChanged: (_) {},
          onRangeChanged: (_) {},
          onAdd: () {},
          onEdit: (_) {},
          onDelete: (_) async {},
          now: DateTime(2026, 11, 29, 10),
        ),
      ),
    );
    expect(find.text('BUGÜN'), findsOneWidget);
    expect(find.text('DÜN · 28 KASIM'), findsOneWidget);
    expect(find.text('26 KASIM PERŞEMBE'), findsOneWidget);
  });
}
