import 'measurement_limits.dart';

const _emptyMessage = 'Bu alanı doldur.';
const _notNumberMessage = 'Geçerli bir sayı gir.';
const _outOfRangeMessage =
    'Bu değer geçerli bir ölçüm aralığında değil, kontrol et.';

// Kilo kolonu numeric(5,2): en fazla 2 ondalık basamak.
final _decimalPattern = RegExp(r'^\d+(\.\d{1,2})?$');
final _integerPattern = RegExp(r'^\d+$');

/// `72,5` ve `72.5` kabul edilir; geçersiz girdi (üstel, negatif, boş,
/// 2'den fazla ondalık basamak) `null`.
double? parseDecimal(String text) {
  final normalized = text.trim().replaceAll(',', '.');
  if (!_decimalPattern.hasMatch(normalized)) return null;
  return double.tryParse(normalized);
}

/// Yalnızca rakamlardan oluşan tam sayı; ondalık veya işaretli girdi `null`.
int? parseInteger(String text) {
  final trimmed = text.trim();
  if (!_integerPattern.hasMatch(trimmed)) return null;
  return int.tryParse(trimmed);
}

String? weightError(String text) {
  if (text.trim().isEmpty) return _emptyMessage;
  final value = parseDecimal(text);
  if (value == null) return _notNumberMessage;
  if (value < MeasurementLimits.weightKgMin ||
      value > MeasurementLimits.weightKgMax) {
    return _outOfRangeMessage;
  }
  return null;
}

String? _integerError(String text, int min, int max) {
  if (text.trim().isEmpty) return _emptyMessage;
  final value = parseInteger(text);
  if (value == null) return _notNumberMessage;
  if (value < min || value > max) return _outOfRangeMessage;
  return null;
}

String? systolicError(String text) => _integerError(
  text,
  MeasurementLimits.systolicMin,
  MeasurementLimits.systolicMax,
);

String? diastolicError(String text) => _integerError(
  text,
  MeasurementLimits.diastolicMin,
  MeasurementLimits.diastolicMax,
);

String? pulseError(String text) =>
    _integerError(text, MeasurementLimits.pulseMin, MeasurementLimits.pulseMax);

/// Tansiyon kaydındaki isteğe bağlı nabız: boş geçerli, dolu ise aralık denetlenir.
String? optionalPulseError(String text) =>
    text.trim().isEmpty ? null : pulseError(text);

String? glucoseError(String text) => _integerError(
  text,
  MeasurementLimits.glucoseMin,
  MeasurementLimits.glucoseMax,
);

String? bloodPressurePairError(int? systolic, int? diastolic) {
  if (systolic == null || diastolic == null) return null;
  if (systolic <= diastolic) {
    return 'Büyük tansiyon küçük tansiyondan büyük olmalı.';
  }
  return null;
}

String? noteError(String? text) {
  if (text != null && text.length > MeasurementLimits.noteMaxLength) {
    return 'Not en fazla ${MeasurementLimits.noteMaxLength} karakter olabilir.';
  }
  return null;
}

String? measuredAtError(DateTime measuredAt, {required DateTime now}) {
  if (measuredAt.isAfter(now)) return 'Gelecekteki bir zaman seçilemez.';
  return null;
}
