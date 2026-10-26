import '../../../core/dates/calendar_date.dart';

// Giriş makullüğü kuralları (data-model §4.4); klinik değerlendirme değildir.
// `today` dışarıdan gelir: doğrudan saat okunmaz.

String? lmpDateError(DateTime? lmp, {required DateTime today}) {
  if (lmp == null) return null;
  if (CalendarDate.daysBetween(today, lmp) > 0) {
    return 'Son adet tarihi bugünden sonra olamaz.';
  }
  return null;
}

String? lmpDateWarning(DateTime? lmp, {required DateTime today}) {
  if (lmp == null) return null;
  if (CalendarDate.daysBetween(lmp, today) > 300) {
    return 'Bu tarih 42 haftadan eski. Lütfen kontrol et.';
  }
  return null;
}

String? doctorDueDateError(DateTime? due, {required DateTime today}) {
  if (due == null) return null;
  final days = CalendarDate.daysBetween(today, due);
  if (days < -28) return 'Bu tarih çok eski, kontrol et.';
  if (days > 280) {
    return 'Tahmini doğum tarihi en fazla 40 hafta sonrası olabilir.';
  }
  return null;
}

String? pregnancyDatesFormError({DateTime? lmpDate, DateTime? doctorDueDate}) {
  if (lmpDate == null && doctorDueDate == null) {
    return 'Son adet tarihini ya da doktorunun verdiği tahmini doğum tarihini gir.';
  }
  if (lmpDate != null &&
      doctorDueDate != null &&
      CalendarDate.daysBetween(lmpDate, doctorDueDate) <= 0) {
    return 'Tahmini doğum tarihi son adet tarihinden sonra olmalı.';
  }
  return null;
}
