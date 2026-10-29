/// SQL CHECK değerleri
/// (`supabase/migrations/*_create_health_measurements.sql`) bunlarla aynı
/// olmalı.
abstract final class MeasurementLimits {
  /// Kilo ölçümü alt sınırı (kg).
  static const double weightKgMin = 20.0;

  /// Kilo ölçümü üst sınırı (kg).
  static const double weightKgMax = 300.0;

  /// Sistolik tansiyon alt sınırı (mmHg).
  static const int systolicMin = 50;

  /// Sistolik tansiyon üst sınırı (mmHg).
  static const int systolicMax = 260;

  /// Diyastolik tansiyon alt sınırı (mmHg).
  static const int diastolicMin = 30;

  /// Diyastolik tansiyon üst sınırı (mmHg).
  static const int diastolicMax = 160;

  /// Nabız alt sınırı (atım/dk).
  static const int pulseMin = 30;

  /// Nabız üst sınırı (atım/dk).
  static const int pulseMax = 220;

  /// Kan şekeri alt sınırı (mg/dL).
  static const int glucoseMin = 20;

  /// Kan şekeri üst sınırı (mg/dL).
  static const int glucoseMax = 600;

  /// Ölçüm notu için en fazla karakter sayısı.
  static const int noteMaxLength = 500;
}
