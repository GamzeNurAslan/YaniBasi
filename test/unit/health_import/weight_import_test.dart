import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/features/health_import/domain/weight_import.dart';
import 'package:yanibasi_app/features/health_import/domain/weight_sample.dart';
import 'package:yanibasi_app/features/measurements/domain/measurement.dart';
import 'package:yanibasi_app/features/measurements/domain/measurement_type.dart';

final _now = DateTime(2026, 11, 25, 10);
final _from = DateTime(2026, 10, 26);

WeightSample sample(DateTime at, double kg) =>
    WeightSample(measuredAt: at, weightKg: kg);

List<WeightSample> candidates(
  List<WeightSample> samples, {
  List<Measurement> existing = const [],
}) => weightImportCandidates(
  samples: samples,
  existing: existing,
  from: _from,
  now: _now,
);

void main() {
  test('en yeni önce, iki ondalığa yuvarlanır', () {
    final result = candidates([
      sample(DateTime(2026, 11, 1, 8), 65.804),
      sample(DateTime(2026, 11, 20, 8), 66.456),
    ]);
    expect(result.map((s) => s.weightKg), [66.46, 65.8]);
  });

  test('DB sınırları: 20 ve 300 geçer, dışı ve sayı olmayan elenir', () {
    final at = DateTime(2026, 11, 20, 8);
    final result = candidates([
      for (final kg in [
        20.0,
        300.0,
        19.98,
        300.02,
        double.nan,
        double.infinity,
      ])
        sample(at, kg),
    ]);
    expect(result.map((s) => s.weightKg), unorderedEquals([20.0, 300.0]));
  });

  test('gelecek ve başlangıçtan önceki değer elenir; sınırlar dahil', () {
    final result = candidates([
      sample(_now, 66),
      sample(_from, 65),
      sample(_now.add(const Duration(minutes: 1)), 67),
      sample(_from.subtract(const Duration(minutes: 1)), 64),
    ]);
    expect(result.map((s) => s.weightKg), [66, 65]);
  });

  test('kayıtlı (aynı dakika, aynı kilo) ve yinelenen değer elenir', () {
    final at = DateTime(2026, 11, 20, 8, 15, 30);
    final existing = Measurement(
      id: 'm1',
      pregnancyId: 'p1',
      type: MeasurementType.weight,
      measuredAt: DateTime(2026, 11, 20, 8, 15),
      weightKg: 66,
    );
    expect(candidates([sample(at, 66)], existing: [existing]), isEmpty);
    expect(candidates([sample(at, 66), sample(at, 66.001)]), hasLength(1));
    // Aynı dakikada farklı kilo ayrı kayıttır.
    expect(candidates([sample(at, 66.5)], existing: [existing]), hasLength(1));
  });

  test('başlangıç son 30 gün, gebelikten önce değil', () {
    expect(
      weightImportFrom(now: _now, pregnancyStart: DateTime(2026, 5, 17)),
      DateTime(2026, 10, 26),
    );
    expect(
      weightImportFrom(now: _now, pregnancyStart: DateTime(2026, 11, 10)),
      DateTime(2026, 11, 10),
    );
  });

  test('girdi kilo türünde, kaynak notuyla', () {
    final input = weightImportInput(sample(_now, 66.5));
    expect(input.type, MeasurementType.weight);
    expect(input.weightKg, 66.5);
    expect(input.measuredAt, _now);
    expect(input.note, weightImportNote);
    expect(input.pulseBpm, isNull);
  });
}
