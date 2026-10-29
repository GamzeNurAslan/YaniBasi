import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/features/measurements/domain/measurement_limits.dart';
import 'package:yanibasi_app/features/measurements/domain/measurement_type.dart';

void main() {
  group('MeasurementType', () {
    test('veritabanı değerleri beklenen türlere karşılık gelir', () {
      expect(MeasurementType.weight.dbValue, 'weight');
      expect(MeasurementType.bloodPressure.dbValue, 'blood_pressure');
      expect(MeasurementType.pulse.dbValue, 'pulse');
      expect(MeasurementType.bloodGlucose.dbValue, 'blood_glucose');
    });

    test('her veritabanı değeri gidiş-dönüş korunur', () {
      for (final type in MeasurementType.values) {
        expect(MeasurementType.fromDb(type.dbValue), type);
      }
    });

    test('bilinmeyen veritabanı değeri ArgumentError fırlatır', () {
      expect(() => MeasurementType.fromDb('bilinmeyen'), throwsArgumentError);
    });

    test('Türkçe etiketleri doğru verir', () {
      expect(MeasurementType.weight.label, 'Kilo');
      expect(MeasurementType.bloodPressure.label, 'Tansiyon');
      expect(MeasurementType.pulse.label, 'Nabız');
      expect(MeasurementType.bloodGlucose.label, 'Kan şekeri');
    });
  });

  group('GlucoseContext', () {
    test('veritabanı değerleri beklenen bağlamlara karşılık gelir', () {
      expect(GlucoseContext.fasting.dbValue, 'fasting');
      expect(GlucoseContext.afterMeal.dbValue, 'after_meal');
      expect(GlucoseContext.random.dbValue, 'random');
    });

    test('her veritabanı değeri gidiş-dönüş korunur', () {
      for (final context in GlucoseContext.values) {
        expect(GlucoseContext.fromDb(context.dbValue), context);
      }
    });

    test('bilinmeyen veritabanı değeri ArgumentError fırlatır', () {
      expect(() => GlucoseContext.fromDb('bilinmeyen'), throwsArgumentError);
    });

    test('Türkçe etiketleri doğru verir', () {
      expect(GlucoseContext.fasting.label, 'Açlık');
      expect(GlucoseContext.afterMeal.label, 'Tokluk');
      expect(GlucoseContext.random.label, 'Rastgele');
    });
  });

  group('MeasurementLimits', () {
    test('veri modeliyle uyumlu sınırları tanımlar', () {
      expect(MeasurementLimits.weightKgMin, 20.0);
      expect(MeasurementLimits.weightKgMax, 300.0);
      expect(MeasurementLimits.systolicMin, 50);
      expect(MeasurementLimits.systolicMax, 260);
      expect(MeasurementLimits.diastolicMin, 30);
      expect(MeasurementLimits.diastolicMax, 160);
      expect(MeasurementLimits.pulseMin, 30);
      expect(MeasurementLimits.pulseMax, 220);
      expect(MeasurementLimits.glucoseMin, 20);
      expect(MeasurementLimits.glucoseMax, 600);
      expect(MeasurementLimits.noteMaxLength, 500);
    });
  });
}
