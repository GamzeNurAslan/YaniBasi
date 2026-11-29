import '../../measurements/domain/measurement_limits.dart';
import '../../measurements/domain/measurement_type.dart';
import 'health_point.dart';
import 'health_reading.dart';

const healthImportDays = 30;

/// Okuma başlangıcı: son 30 gün, ama gebelik başlangıcından önce değil.
DateTime healthImportFrom({
  required DateTime now,
  required DateTime pregnancyStart,
}) {
  final recent = DateTime(now.year, now.month, now.day - healthImportDays);
  return recent.isAfter(pregnancyStart) ? recent : pregnancyStart;
}

enum HealthImportStatus { idle, unavailable, denied, ready, done }

/// Ekranda gösterilen nabız notu (BT7.H0 nabız kararı).
const pulseSeriesNote =
    'Saatin sürekli nabız takibi aktarılmaz; tek ölçümler ve dinlenme nabzı '
    'aktarılır.';

/// Ham noktaları aktarılabilir kayıtlara çevirir, en yeni önce.
///
/// - Tansiyon: sistolik ve diyastolik aynı kayıt kimliğiyle eşleşir; biri
///   yoksa kayıt alınmaz. Sistolik diyastolikten büyük değilse aralık dışı.
/// - Kan şekeri: mg/dL, tam sayıya yuvarlanır; bağlamı kullanıcı seçer.
/// - Nabız: dinlenme nabzı ve **tek örnekli** nabız kayıtları; çok örnekli
///   seriler (saatin sürekli takibi) alınmaz. Ortalama gibi üretilmiş değer yok.
/// - Aralıklar elle girişle aynı (`MeasurementLimits`); dışındakiler
///   `outOfRange` olarak listede kalır.
/// - [from]–[now] dışındaki ve sayı olmayan değerler atılır.
List<HealthReading> buildHealthReadings({
  required List<HealthPoint> points,
  required DateTime from,
  required DateTime now,
}) {
  bool inWindow(HealthPoint p) =>
      p.value.isFinite && !p.at.isBefore(from) && !p.at.isAfter(now);

  final usable = points.where(inWindow).toList();
  final readings = <HealthReading>[];

  // Tansiyon çiftleri.
  final systolic = <String, HealthPoint>{};
  final diastolic = <String, HealthPoint>{};
  // Nabız örnek sayısı kayıt başına (paket her örneği ayrı nokta yapar).
  final heartRateById = <String, List<HealthPoint>>{};

  for (final p in usable) {
    switch (p.kind) {
      case HealthPointKind.weight:
        final kg = (p.value * 100).round() / 100; // numeric(5,2)
        readings.add(
          HealthReading(
            externalId: 'w:${p.recordId}',
            type: MeasurementType.weight,
            measuredAt: p.at,
            weightKg: kg,
            sourceApp: p.sourceApp,
            outOfRange:
                kg < MeasurementLimits.weightKgMin ||
                kg > MeasurementLimits.weightKgMax,
          ),
        );
      case HealthPointKind.systolic:
        systolic[p.recordId] = p;
      case HealthPointKind.diastolic:
        diastolic[p.recordId] = p;
      case HealthPointKind.glucose:
        final mg = p.value.round();
        readings.add(
          HealthReading(
            externalId: 'bg:${p.recordId}',
            type: MeasurementType.bloodGlucose,
            measuredAt: p.at,
            glucoseMgDl: mg,
            sourceApp: p.sourceApp,
            outOfRange: !_inRange(
              mg,
              MeasurementLimits.glucoseMin,
              MeasurementLimits.glucoseMax,
            ),
          ),
        );
      case HealthPointKind.restingHeartRate:
        readings.add(_pulse('rhr:${p.recordId}', p, resting: true));
      case HealthPointKind.heartRate:
        (heartRateById[p.recordId] ??= []).add(p);
    }
  }

  for (final MapEntry(key: id, value: sys) in systolic.entries) {
    final dia = diastolic[id];
    if (dia == null) continue;
    final s = sys.value.round();
    final d = dia.value.round();
    readings.add(
      HealthReading(
        externalId: 'bp:$id',
        type: MeasurementType.bloodPressure,
        measuredAt: sys.at,
        systolicMmhg: s,
        diastolicMmhg: d,
        sourceApp: sys.sourceApp,
        outOfRange:
            s <= d ||
            !_inRange(
              s,
              MeasurementLimits.systolicMin,
              MeasurementLimits.systolicMax,
            ) ||
            !_inRange(
              d,
              MeasurementLimits.diastolicMin,
              MeasurementLimits.diastolicMax,
            ),
      ),
    );
  }

  for (final MapEntry(key: id, value: samples) in heartRateById.entries) {
    if (samples.length != 1) continue; // seri: aktarılmaz
    readings.add(_pulse('hr:$id', samples.single, resting: false));
  }

  return readings..sort((a, b) => b.measuredAt.compareTo(a.measuredAt));
}

HealthReading _pulse(
  String externalId,
  HealthPoint p, {
  required bool resting,
}) {
  final bpm = p.value.round();
  return HealthReading(
    externalId: externalId,
    type: MeasurementType.pulse,
    measuredAt: p.at,
    pulseBpm: bpm,
    isRestingPulse: resting,
    sourceApp: p.sourceApp,
    outOfRange: !_inRange(
      bpm,
      MeasurementLimits.pulseMin,
      MeasurementLimits.pulseMax,
    ),
  );
}

bool _inRange(int v, int min, int max) => v >= min && v <= max;

/// Paket adını kullanıcıya gösterilecek ada çevirir; bilinmiyorsa paket adı.
String sourceAppLabel(String packageName) => switch (packageName) {
  'com.sec.android.app.shealth' => 'Samsung Health',
  'com.google.android.apps.fitness' => 'Fit',
  'com.fitbit.FitbitMobile' => 'Fitbit',
  'com.google.android.apps.healthdata' => 'Health Connect',
  '' => 'Health Connect',
  _ => packageName,
};
