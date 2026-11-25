import '../../measurements/domain/measurement.dart';
import '../../measurements/domain/measurement_input.dart';
import '../../measurements/domain/measurement_limits.dart';
import '../../measurements/domain/measurement_type.dart';
import 'weight_sample.dart';

/// Aktarılan kaydın kaynağı notta tutulur: prototipte yeni kolon yok.
const weightImportNote = 'Health Connect\'ten aktarıldı';

const weightImportDays = 30;

/// Okuma başlangıcı: son 30 gün, ama gebelik başlangıcından önce değil.
DateTime weightImportFrom({
  required DateTime now,
  required DateTime pregnancyStart,
}) {
  final recent = DateTime(now.year, now.month, now.day - weightImportDays);
  return recent.isAfter(pregnancyStart) ? recent : pregnancyStart;
}

/// Aktarılabilecek kayıtlar, en yeni önce. Geçersiz, aralık dışı ve zaten
/// kayıtlı (aynı dakika, aynı kilo) değerler elenir.
List<WeightSample> weightImportCandidates({
  required List<WeightSample> samples,
  required List<Measurement> existing,
  required DateTime from,
  required DateTime now,
}) {
  final seen = <(DateTime, int)>{
    for (final m in existing)
      if (m.type == MeasurementType.weight && m.weightKg != null)
        _key(m.measuredAt, m.weightKg!),
  };
  final result = <WeightSample>[];
  for (final sample in samples) {
    final raw = sample.weightKg;
    final at = sample.measuredAt;
    if (!raw.isFinite || at.isBefore(from) || at.isAfter(now)) continue;
    // Kolon numeric(5,2): iki ondalık.
    final kg = (raw * 100).round() / 100;
    if (kg < MeasurementLimits.weightKgMin ||
        kg > MeasurementLimits.weightKgMax) {
      continue;
    }
    if (seen.add(_key(at, kg))) {
      result.add(WeightSample(measuredAt: at, weightKg: kg));
    }
  }
  return result..sort((a, b) => b.measuredAt.compareTo(a.measuredAt));
}

MeasurementInput weightImportInput(WeightSample sample) => MeasurementInput(
  type: MeasurementType.weight,
  measuredAt: sample.measuredAt,
  weightKg: sample.weightKg,
  note: weightImportNote,
);

(DateTime, int) _key(DateTime at, double kg) => (
  DateTime(at.year, at.month, at.day, at.hour, at.minute),
  (kg * 100).round(),
);
