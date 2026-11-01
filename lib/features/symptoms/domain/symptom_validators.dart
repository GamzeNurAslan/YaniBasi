/// SQL CHECK değerleriyle (data-model §5.8) aynı olmalı.
abstract final class SymptomLimits {
  static const int severityMin = 1;
  static const int severityMax = 5;
  static const int noteMaxLength = 500;

  /// Şiddet 1–5 için kullanıcıya gösterilen etiketler.
  static const severityLabels = [
    'Çok hafif',
    'Hafif',
    'Orta',
    'Şiddetli',
    'Çok şiddetli',
  ];
}

String severityLabel(int severity) =>
    SymptomLimits.severityLabels[severity - SymptomLimits.severityMin];

String? symptomNoteError(String? text) {
  if (text != null && text.length > SymptomLimits.noteMaxLength) {
    return 'Not en fazla ${SymptomLimits.noteMaxLength} karakter olabilir.';
  }
  return null;
}

String? loggedAtError(DateTime loggedAt, {required DateTime now}) {
  if (loggedAt.isAfter(now)) return 'Gelecekteki bir zaman seçilemez.';
  return null;
}
