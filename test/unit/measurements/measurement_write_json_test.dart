import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/features/measurements/data/measurement_repository.dart';
import 'package:yanibasi_app/features/measurements/domain/measurement.dart';
import 'package:yanibasi_app/features/measurements/domain/measurement_input.dart';
import 'package:yanibasi_app/features/measurements/domain/measurement_type.dart';

final _at = DateTime.utc(2026, 11, 12, 6, 30).toLocal();

const _valueColumns = [
  'weight_kg',
  'systolic_mmhg',
  'diastolic_mmhg',
  'pulse_bpm',
  'glucose_mg_dl',
  'glucose_context',
];

void _expectOnly(Map<String, dynamic> json, Map<String, Object> filled) {
  for (final column in _valueColumns) {
    expect(json.containsKey(column), isTrue, reason: '$column anahtarı yok');
    expect(json[column], filled[column], reason: column);
  }
}

void main() {
  test('kilo: yalnızca weight_kg dolu, diğerleri açıkça null', () {
    final json = MeasurementRepository.toWriteJson(
      MeasurementInput(
        type: MeasurementType.weight,
        measuredAt: _at,
        weightKg: 72.5,
        systolicMmhg: 120, // forma yanlışlıkla kalmış değer gönderilmez
        note: 'sabah',
      ),
    );
    expect(json['type'], 'weight');
    expect(json['note'], 'sabah');
    _expectOnly(json, {'weight_kg': 72.5});
  });

  test('tansiyon: büyük, küçük ve isteğe bağlı nabız', () {
    final json = MeasurementRepository.toWriteJson(
      MeasurementInput(
        type: MeasurementType.bloodPressure,
        measuredAt: _at,
        systolicMmhg: 120,
        diastolicMmhg: 80,
        pulseBpm: 72,
        weightKg: 70,
      ),
    );
    expect(json['type'], 'blood_pressure');
    _expectOnly(json, {
      'systolic_mmhg': 120,
      'diastolic_mmhg': 80,
      'pulse_bpm': 72,
    });
  });

  test('nabız: yalnızca pulse_bpm', () {
    final json = MeasurementRepository.toWriteJson(
      MeasurementInput(
        type: MeasurementType.pulse,
        measuredAt: _at,
        pulseBpm: 88,
        glucoseMgDl: 95,
      ),
    );
    expect(json['type'], 'pulse');
    _expectOnly(json, {'pulse_bpm': 88});
  });

  test('kan şekeri: değer ve bağlam dbValue olarak', () {
    final json = MeasurementRepository.toWriteJson(
      MeasurementInput(
        type: MeasurementType.bloodGlucose,
        measuredAt: _at,
        glucoseMgDl: 95,
        glucoseContext: GlucoseContext.fasting,
        pulseBpm: 70,
      ),
    );
    expect(json['type'], 'blood_glucose');
    _expectOnly(json, {'glucose_mg_dl': 95, 'glucose_context': 'fasting'});
  });

  test('tür değişince eski türün değeri null gönderilir', () {
    // Önce kilo olarak kaydedilmiş satır nabza çevriliyor.
    final json = MeasurementRepository.toWriteJson(
      MeasurementInput(
        type: MeasurementType.pulse,
        measuredAt: _at,
        weightKg: 72.5,
        pulseBpm: 80,
      ),
    );
    expect(json['weight_kg'], isNull);
    expect(json.containsKey('weight_kg'), isTrue);
    expect(json['pulse_bpm'], 80);
  });

  test('measured_at UTC ISO 8601 olarak yazılır', () {
    final json = MeasurementRepository.toWriteJson(
      MeasurementInput(
        type: MeasurementType.pulse,
        measuredAt: _at,
        pulseBpm: 70,
      ),
    );
    expect(json['measured_at'], '2026-11-12T06:30:00.000Z');
  });

  test('id, user_id, pregnancy_id ve zaman damgaları gövdede yok', () {
    final json = MeasurementRepository.toWriteJson(
      MeasurementInput(
        type: MeasurementType.pulse,
        measuredAt: _at,
        pulseBpm: 70,
      ),
    );
    for (final key in [
      'id',
      'user_id',
      'pregnancy_id',
      'created_at',
      'updated_at',
    ]) {
      expect(json.containsKey(key), isFalse, reason: key);
    }
  });

  test('gidiş-dönüş: yazılan gövde aynı ölçüm olarak geri okunur', () {
    final input = MeasurementInput(
      type: MeasurementType.bloodGlucose,
      measuredAt: _at,
      glucoseMgDl: 140,
      glucoseContext: GlucoseContext.afterMeal,
      note: 'öğle',
    );
    final m = Measurement.fromJson({
      ...MeasurementRepository.toWriteJson(input),
      'id': 'm1',
      'pregnancy_id': 'p1',
    });
    expect(m.type, input.type);
    expect(m.measuredAt, input.measuredAt);
    expect(m.glucoseMgDl, 140);
    expect(m.glucoseContext, GlucoseContext.afterMeal);
    expect(m.note, 'öğle');
    expect(m.weightKg, isNull);
  });
}
