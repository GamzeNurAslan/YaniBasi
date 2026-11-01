import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:yanibasi_app/features/measurements/domain/measurement.dart';
import 'package:yanibasi_app/features/measurements/domain/measurement_type.dart';
import 'package:yanibasi_app/features/measurements/presentation/measurement_format.dart';

void main() {
  Measurement measurement({
    required MeasurementType type,
    DateTime? measuredAt,
    double? weightKg,
    int? systolicMmhg,
    int? diastolicMmhg,
    int? pulseBpm,
    int? glucoseMgDl,
    GlucoseContext? glucoseContext,
  }) {
    return Measurement(
      id: 'measurement-1',
      pregnancyId: 'pregnancy-1',
      type: type,
      measuredAt: measuredAt ?? DateTime(2026, 11, 12, 9, 30),
      weightKg: weightKg,
      systolicMmhg: systolicMmhg,
      diastolicMmhg: diastolicMmhg,
      pulseBpm: pulseBpm,
      glucoseMgDl: glucoseMgDl,
      glucoseContext: glucoseContext,
    );
  }

  setUpAll(() async {
    await initializeDateFormatting('tr_TR');
  });

  group('formatMeasurementValue', () {
    test('kilo değerini Türkçe ondalıkla gösterir', () {
      final item = measurement(type: MeasurementType.weight, weightKg: 72.5);

      expect(formatMeasurementValue(item), '72,5 kg');
    });

    test('tansiyonu ve varsa nabzı gösterir', () {
      final item = measurement(
        type: MeasurementType.bloodPressure,
        systolicMmhg: 120,
        diastolicMmhg: 80,
        pulseBpm: 72,
      );

      expect(formatMeasurementValue(item), '120/80 mmHg · nabız 72');
    });

    test('nabzı gösterir', () {
      final item = measurement(type: MeasurementType.pulse, pulseBpm: 72);

      expect(formatMeasurementValue(item), '72 atım/dk');
    });

    test('kan şekerini ve bağlamını gösterir', () {
      final item = measurement(
        type: MeasurementType.bloodGlucose,
        glucoseMgDl: 95,
        glucoseContext: GlucoseContext.fasting,
      );

      expect(formatMeasurementValue(item), '95 mg/dl · açlık');
    });
  });

  test('ölçüm tarihini kısa Türkçe tarih ve saatle gösterir', () {
    expect(formatMeasuredAt(DateTime(2026, 11, 12, 9, 30)), '12 Kas 09:30');
  });
}
