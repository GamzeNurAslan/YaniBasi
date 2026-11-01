const _emptyMessage = 'Bu alanı doldur.';

/// Kolon sınırları `appointments` tablosuyla aynıdır (DB `btrim` sonrası sayar).
const _titleMax = 120;
const _doctorNameMax = 120;
const _locationMax = 200;
const _notesMax = 2000;

String? _maxError(String? value, int max, String message) =>
    (value ?? '').trim().length > max ? message : null;

String? titleError(String? value) {
  if ((value ?? '').trim().isEmpty) return _emptyMessage;
  return _maxError(
    value,
    _titleMax,
    'Başlık en fazla $_titleMax karakter olabilir.',
  );
}

String? doctorNameError(String? value) => _maxError(
  value,
  _doctorNameMax,
  'Doktor adı en fazla $_doctorNameMax karakter olabilir.',
);

String? locationError(String? value) => _maxError(
  value,
  _locationMax,
  'Yer en fazla $_locationMax karakter olabilir.',
);

String? notesError(String? value) =>
    _maxError(value, _notesMax, 'Not en fazla $_notesMax karakter olabilir.');

/// Geçmiş tarih için engellemeyen uyarı; gelecek veya aynı an için null.
String? scheduledAtWarning(DateTime at, DateTime now) => at.isBefore(now)
    ? 'Bu tarih geçmişte. Geçmiş bir randevuyu kaydediyorsan sorun yok.'
    : null;
