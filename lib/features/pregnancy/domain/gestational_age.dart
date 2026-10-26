import '../../../core/dates/calendar_date.dart';

/// Tahmini doğum tarihinin (TDT) nereden geldiği.
enum EddSource {
  /// Doktorun verdiği TDT (varsa her zaman önceliklidir).
  doctor,

  /// Son adet tarihinden (SAT) hesaplanan TDT.
  lmp,
}

/// Belirli bir günde gebeliğin hesaplanmış durumu.
class GestationalAge {
  const GestationalAge({
    required this.edd,
    required this.eddSource,
    required this.gaDays,
    required this.daysToEdd,
  });

  /// Tahmini doğum tarihi (yalnızca tarih).
  final DateTime edd;

  /// TDT'nin kaynağı.
  final EddSource eddSource;

  /// Gebelik yaşı (gün): 280 − (TDT − bugün). Gebelik başlamadıysa negatif olabilir.
  final int gaDays;

  /// TDT'ye kalan gün; negatifse TDT geçmiştir.
  final int daysToEdd;

  /// Tamamlanan hafta (negatif yaşta 0).
  int get weeks => gaDays < 0 ? 0 : gaDays ~/ 7;

  /// Haftanın üstündeki gün (0–6; negatif yaşta 0).
  int get days => gaDays < 0 ? 0 : gaDays % 7;

  /// Trimester: 1 (gaDays < 98), 2 (< 196), 3.
  int get trimester => gaDays < 98 ? 1 : (gaDays < 196 ? 2 : 3);

  /// TDT geçtiyse true.
  bool get isPastDue => daysToEdd < 0;

  /// 42 haftayı (294 gün) aştıysa true.
  bool get isBeyond42Weeks => gaDays > 294;

  /// Gebeliğin başlangıcı sayılan tarih (TDT − 280 gün).
  DateTime get pregnancyStart => CalendarDate.addDays(edd, -280);
}

/// Gebelik yaşını hesaplar. Saf fonksiyondur; "bugün" dışarıdan verilir.
///
/// Doktor TDT'si varsa o kullanılır, yoksa SAT + 280 gün. İkisi de `null`
/// ise [ArgumentError] fırlatır.
GestationalAge calculateGestationalAge({
  DateTime? lmpDate,
  DateTime? doctorDueDate,
  required DateTime today,
}) {
  if (lmpDate == null && doctorDueDate == null) {
    throw ArgumentError('SAT veya doktor TDT\'si gerekli.');
  }
  final DateTime edd = doctorDueDate != null
      ? CalendarDate.dateOnly(doctorDueDate)
      : CalendarDate.addDays(CalendarDate.dateOnly(lmpDate!), 280);
  final daysToEdd = CalendarDate.daysBetween(CalendarDate.dateOnly(today), edd);
  return GestationalAge(
    edd: edd,
    eddSource: doctorDueDate != null ? EddSource.doctor : EddSource.lmp,
    gaDays: 280 - daysToEdd,
    daysToEdd: daysToEdd,
  );
}
