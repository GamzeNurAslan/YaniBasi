import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/features/measurements/domain/measurement.dart';
import 'package:yanibasi_app/features/measurements/domain/measurement_series.dart';
import 'package:yanibasi_app/features/measurements/domain/measurement_type.dart';

void main() {
  final now = DateTime(2026, 11, 1, 14, 30);
  final pregnancyStart = DateTime(2026, 5, 17, 17, 45);

  Measurement measurement({
    required String id,
    required DateTime measuredAt,
    MeasurementType type = MeasurementType.weight,
    double? weightKg,
  }) {
    return Measurement(
      id: id,
      pregnancyId: 'pregnancy-1',
      type: type,
      measuredAt: measuredAt,
      weightKg: weightKg,
    );
  }

  group('MeasurementRange', () {
    test('Türkçe etiketleri vardır', () {
      expect(MeasurementRange.last7Days.label, 'Son 7 gün');
      expect(MeasurementRange.last30Days.label, 'Son 30 gün');
      expect(
        MeasurementRange.sincePregnancyStart.label,
        'Gebelik başından beri',
      );
    });
  });

  group('rangeBounds', () {
    test('son 7 günün başlangıcı bugünden 6 gün önce gece yarısıdır', () {
      final bounds = rangeBounds(
        MeasurementRange.last7Days,
        now: now,
        pregnancyStart: pregnancyStart,
      );

      expect(bounds.from, DateTime(2026, 10, 26));
      expect(bounds.to, now);
    });

    test('son 30 günün başlangıcı bugünden 29 gün önce gece yarısıdır', () {
      final bounds = rangeBounds(
        MeasurementRange.last30Days,
        now: now,
        pregnancyStart: pregnancyStart,
      );

      expect(bounds.from, DateTime(2026, 10, 3));
      expect(bounds.to, now);
    });

    test('gebelik başlangıcı tarih kısmıyla kullanılır', () {
      final bounds = rangeBounds(
        MeasurementRange.sincePregnancyStart,
        now: now,
        pregnancyStart: pregnancyStart,
      );

      expect(bounds.from, DateTime(2026, 5, 17));
      expect(bounds.to, now);
    });
  });

  group('filterByRange', () {
    test('sınırdaki ölçümleri içerir, aralık dışındakileri içermez', () {
      final bounds = (
        from: DateTime(2026, 10, 26),
        to: DateTime(2026, 11, 1, 14, 30),
      );
      final items = [
        measurement(
          id: 'before',
          measuredAt: DateTime(2026, 10, 25, 23, 59),
          weightKg: 60,
        ),
        measurement(id: 'from', measuredAt: bounds.from, weightKg: 61),
        measurement(id: 'to', measuredAt: bounds.to, weightKg: 62),
        measurement(
          id: 'after',
          measuredAt: DateTime(2026, 11, 1, 14, 31),
          weightKg: 63,
        ),
      ];

      final result = filterByRange(items, bounds);

      expect(result.map((item) => item.id), ['from', 'to']);
    });

    test('boş liste için boş sonuç döndürür', () {
      final result = filterByRange(const [], (
        from: DateTime(2026, 10, 1),
        to: DateTime(2026, 10, 31),
      ));

      expect(result, isEmpty);
    });
  });

  group('weightSeries', () {
    test('yalnızca kilo ölçümlerini eskiden yeniye sıralar', () {
      final early = DateTime(2026, 10, 10, 9);
      final late = DateTime(2026, 10, 20, 9);

      final result = weightSeries([
        measurement(id: 'late-weight', measuredAt: late, weightKg: 71.5),
        measurement(
          id: 'pulse',
          measuredAt: DateTime(2026, 10, 15, 9),
          type: MeasurementType.pulse,
        ),
        measurement(id: 'early-weight', measuredAt: early, weightKg: 70),
      ]);

      expect(result.map((point) => point.at), [early, late]);
      expect(result.map((point) => point.kg), [70, 71.5]);
    });

    test('boş liste için boş kilo serisi döndürür', () {
      expect(weightSeries(const []), isEmpty);
    });
  });
}
