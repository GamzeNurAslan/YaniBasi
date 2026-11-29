/// Health Connect'ten okunan tek nokta (`health` paketinin `HealthDataPoint`'i
/// sadeleştirilmiş). Tansiyon kaydı paket tarafından sistolik ve diyastolik
/// diye iki noktaya bölünür; nabız kaydı her örnek için bir nokta verir.
/// Aynı kayda ait noktaların [recordId]'si aynıdır.
enum HealthPointKind {
  weight,
  systolic,
  diastolic,
  glucose,
  heartRate,
  restingHeartRate,
}

class HealthPoint {
  const HealthPoint({
    required this.kind,
    required this.recordId,
    required this.at,
    required this.value,
    this.sourceApp = '',
  });

  final HealthPointKind kind;

  /// Health Connect kayıt kimliği.
  final String recordId;

  /// Yerel saat.
  final DateTime at;

  /// Kilo kg, tansiyon mmHg, kan şekeri mg/dL, nabız atım/dk.
  final double value;

  /// Veriyi Health Connect'e yazan uygulamanın paket adı.
  final String sourceApp;
}
