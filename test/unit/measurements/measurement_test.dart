import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/features/measurements/domain/measurement.dart';
import 'package:yanibasi_app/features/measurements/domain/measurement_type.dart';

Map<String, dynamic> _row(Map<String, dynamic> values) => {
  'id': 'm1',
  'pregnancy_id': 'p1',
  'measured_at': '2026-11-12T06:30:00+00:00',
  'weight_kg': null,
  'systolic_mmhg': null,
  'diastolic_mmhg': null,
  'pulse_bpm': null,
  'glucose_mg_dl': null,
  'glucose_context': null,
  'note': null,
  ...values,
};

void main() {
  test('kilo: ondalıklı weight_kg double olarak okunur', () {
    final m = Measurement.fromJson(
      _row({'type': 'weight', 'weight_kg': 72.5, 'note': 'sabah'}),
    );
    expect(m.id, 'm1');
    expect(m.pregnancyId, 'p1');
    expect(m.type, MeasurementType.weight);
    expect(m.weightKg, 72.5);
    expect(m.note, 'sabah');
    expect(m.systolicMmhg, isNull);
    expect(m.glucoseContext, isNull);
  });

  test('kilo: tam sayı gelen weight_kg da double olur', () {
    final m = Measurement.fromJson(_row({'type': 'weight', 'weight_kg': 72}));
    expect(m.weightKg, 72.0);
    expect(m.weightKg, isA<double>());
  });

  test('tansiyon: nabız isteğe bağlı', () {
    final withPulse = Measurement.fromJson(
      _row({
        'type': 'blood_pressure',
        'systolic_mmhg': 120,
        'diastolic_mmhg': 80,
        'pulse_bpm': 72,
      }),
    );
    expect(withPulse.type, MeasurementType.bloodPressure);
    expect(withPulse.systolicMmhg, 120);
    expect(withPulse.diastolicMmhg, 80);
    expect(withPulse.pulseBpm, 72);

    final withoutPulse = Measurement.fromJson(
      _row({
        'type': 'blood_pressure',
        'systolic_mmhg': 118,
        'diastolic_mmhg': 76,
      }),
    );
    expect(withoutPulse.pulseBpm, isNull);
  });

  test('nabız', () {
    final m = Measurement.fromJson(_row({'type': 'pulse', 'pulse_bpm': 88}));
    expect(m.type, MeasurementType.pulse);
    expect(m.pulseBpm, 88);
    expect(m.weightKg, isNull);
  });

  test('kan şekeri: bağlam okunur', () {
    final m = Measurement.fromJson(
      _row({
        'type': 'blood_glucose',
        'glucose_mg_dl': 95,
        'glucose_context': 'after_meal',
      }),
    );
    expect(m.type, MeasurementType.bloodGlucose);
    expect(m.glucoseMgDl, 95);
    expect(m.glucoseContext, GlucoseContext.afterMeal);
  });

  test('measured_at yerel saate çevrilir, an korunur', () {
    final m = Measurement.fromJson(_row({'type': 'pulse', 'pulse_bpm': 70}));
    expect(m.measuredAt.isUtc, isFalse);
    expect(m.measuredAt.toUtc(), DateTime.utc(2026, 11, 12, 6, 30));
  });

  test('bilinmeyen tür ArgumentError fırlatır', () {
    expect(
      () => Measurement.fromJson(_row({'type': 'temperature'})),
      throwsArgumentError,
    );
  });

  test('bilinmeyen kan şekeri bağlamı ArgumentError fırlatır', () {
    expect(
      () => Measurement.fromJson(
        _row({
          'type': 'blood_glucose',
          'glucose_mg_dl': 95,
          'glucose_context': 'night',
        }),
      ),
      throwsArgumentError,
    );
  });
}
