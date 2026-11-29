// BT7.H4: Health Connect noktalarından aktarılabilir kayıtlar (saf).
import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/features/health_import/domain/health_import.dart';
import 'package:yanibasi_app/features/health_import/domain/health_point.dart';
import 'package:yanibasi_app/features/health_import/domain/health_reading.dart';
import 'package:yanibasi_app/features/measurements/domain/measurement_type.dart';

final _now = DateTime(2026, 11, 25, 10);
final _from = DateTime(2026, 10, 26);

HealthPoint _p(HealthPointKind kind, String id, double value, {DateTime? at}) =>
    HealthPoint(
      kind: kind,
      recordId: id,
      at: at ?? DateTime(2026, 11, 20, 8),
      value: value,
    );

List<HealthReading> _build(List<HealthPoint> points) =>
    buildHealthReadings(points: points, from: _from, now: _now);

void main() {
  group('kilo', () {
    test('iki ondalığa yuvarlanır, kimlik w: önekli', () {
      final r = _build([_p(HealthPointKind.weight, 'a', 66.456)]).single;
      expect(r.type, MeasurementType.weight);
      expect(r.weightKg, 66.46);
      expect(r.externalId, 'w:a');
      expect(r.selectable, isTrue);
    });

    test('aralık dışı (20–300) listede kalır ama seçilemez', () {
      final r = _build([_p(HealthPointKind.weight, 'a', 12)]).single;
      expect(r.outOfRange, isTrue);
      expect(r.selectable, isFalse);
    });
  });

  group('tansiyon', () {
    test('sistolik ve diyastolik aynı kayıt kimliğiyle eşleşir', () {
      final r = _build([
        _p(HealthPointKind.systolic, 'x', 118.4),
        _p(HealthPointKind.diastolic, 'x', 76.2),
      ]).single;
      expect(r.type, MeasurementType.bloodPressure);
      expect((r.systolicMmhg, r.diastolicMmhg), (118, 76));
      expect(r.pulseBpm, isNull);
      expect(r.externalId, 'bp:x');
      expect(r.selectable, isTrue);
    });

    test('farklı kayıtların değerleri karışmaz', () {
      final readings = _build([
        _p(HealthPointKind.systolic, 'x', 118),
        _p(HealthPointKind.diastolic, 'y', 70),
        _p(HealthPointKind.systolic, 'y', 125),
        _p(HealthPointKind.diastolic, 'x', 76),
      ]);
      final byId = {for (final r in readings) r.externalId: r};
      expect(
        (byId['bp:x']!.systolicMmhg, byId['bp:x']!.diastolicMmhg),
        (118, 76),
      );
      expect(
        (byId['bp:y']!.systolicMmhg, byId['bp:y']!.diastolicMmhg),
        (125, 70),
      );
    });

    test('eşi olmayan yarım kayıt alınmaz', () {
      expect(_build([_p(HealthPointKind.systolic, 'x', 118)]), isEmpty);
      expect(_build([_p(HealthPointKind.diastolic, 'x', 76)]), isEmpty);
    });

    test(
      'sistolik diyastolikten büyük değilse ya da aralık dışıysa seçilemez',
      () {
        for (final (s, d) in [(80.0, 80.0), (300.0, 80.0), (120.0, 20.0)]) {
          final r = _build([
            _p(HealthPointKind.systolic, 'x', s),
            _p(HealthPointKind.diastolic, 'x', d),
          ]).single;
          expect(r.outOfRange, isTrue, reason: '$s/$d');
        }
      },
    );
  });

  group('kan şekeri', () {
    test('mg/dL tam sayıya yuvarlanır; bağlam olmadan girdi üretilmez', () {
      final r = _build([_p(HealthPointKind.glucose, 'g', 91.6)]).single;
      expect(r.type, MeasurementType.bloodGlucose);
      expect(r.glucoseMgDl, 92);
      expect(r.externalId, 'bg:g');
      expect(() => r.toInput(), throwsArgumentError);
      final input = r.toInput(glucoseContext: GlucoseContext.fasting);
      expect(input.glucoseContext, GlucoseContext.fasting);
      expect(input.glucoseMgDl, 92);
    });

    test('aralık dışı (20–600) seçilemez', () {
      expect(
        _build([_p(HealthPointKind.glucose, 'g', 700)]).single.outOfRange,
        isTrue,
      );
    });
  });

  group('nabız', () {
    test('dinlenme nabzı alınır', () {
      final r = _build([_p(HealthPointKind.restingHeartRate, 'r', 64)]).single;
      expect(r.type, MeasurementType.pulse);
      expect(r.pulseBpm, 64);
      expect(r.isRestingPulse, isTrue);
      expect(r.externalId, 'rhr:r');
    });

    test('tek örnekli nabız kaydı alınır', () {
      final r = _build([_p(HealthPointKind.heartRate, 'h', 78)]).single;
      expect(r.pulseBpm, 78);
      expect(r.isRestingPulse, isFalse);
      expect(r.externalId, 'hr:h');
    });

    test('çok örnekli seri alınmaz, ortalama da üretilmez', () {
      final readings = _build([
        _p(HealthPointKind.heartRate, 's', 90, at: DateTime(2026, 11, 20, 10)),
        _p(HealthPointKind.heartRate, 's', 95, at: DateTime(2026, 11, 20, 11)),
      ]);
      expect(readings, isEmpty);
    });

    test('aralık dışı (30–220) seçilemez', () {
      expect(
        _build([_p(HealthPointKind.restingHeartRate, 'r', 25)])
            .single
            .outOfRange,
        isTrue,
      );
    });
  });

  test('pencere dışı ve sayı olmayan değerler atılır; en yeni önce', () {
    final readings = _build([
      _p(HealthPointKind.weight, 'eski', 60, at: DateTime(2026, 10, 1)),
      _p(HealthPointKind.weight, 'gelecek', 60, at: DateTime(2026, 11, 26)),
      _p(HealthPointKind.weight, 'nan', double.nan),
      _p(HealthPointKind.weight, 'a', 60, at: DateTime(2026, 11, 1)),
      _p(HealthPointKind.restingHeartRate, 'b', 70, at: DateTime(2026, 11, 2)),
    ]);
    expect(readings.map((r) => r.externalId), ['rhr:b', 'w:a']);
  });

  test('okuma başlangıcı: son 30 gün, gebelikten önce değil', () {
    expect(
      healthImportFrom(now: _now, pregnancyStart: DateTime(2026, 5, 17)),
      DateTime(2026, 10, 26),
    );
    expect(
      healthImportFrom(now: _now, pregnancyStart: DateTime(2026, 11, 10)),
      DateTime(2026, 11, 10),
    );
  });

  test('kaynak uygulama adı', () {
    expect(sourceAppLabel('com.sec.android.app.shealth'), 'Samsung Health');
    expect(sourceAppLabel(''), 'Health Connect');
    expect(sourceAppLabel('com.ornek.tarti'), 'com.ornek.tarti');
  });

  test('tür başına kimlik önekleri çakışmaz', () {
    final readings = _build([
      _p(HealthPointKind.weight, 'ayni', 60),
      _p(HealthPointKind.glucose, 'ayni', 90),
      _p(HealthPointKind.restingHeartRate, 'ayni', 70),
    ]);
    expect(readings.map((r) => r.externalId).toSet(), {
      'w:ayni',
      'bg:ayni',
      'rhr:ayni',
    });
  });
}
