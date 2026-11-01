import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/features/appointments/domain/appointment_validators.dart';

void main() {
  test('titleError: boş ve yalnız boşluk, 120 sınırı', () {
    expect(titleError(''), 'Bu alanı doldur.');
    expect(titleError('   '), 'Bu alanı doldur.');
    expect(titleError(null), 'Bu alanı doldur.');
    expect(titleError('a' * 120), isNull);
    expect(titleError('a' * 121), 'Başlık en fazla 120 karakter olabilir.');
    expect(titleError('  Kontrol  '), isNull);
  });

  test('doctorNameError: isteğe bağlı, ≤ 120', () {
    expect(doctorNameError(''), isNull);
    expect(doctorNameError(null), isNull);
    expect(doctorNameError('a' * 120), isNull);
    expect(
      doctorNameError('a' * 121),
      'Doktor adı en fazla 120 karakter olabilir.',
    );
  });

  test('locationError: isteğe bağlı, ≤ 200', () {
    expect(locationError(''), isNull);
    expect(locationError('a' * 200), isNull);
    expect(locationError('a' * 201), 'Yer en fazla 200 karakter olabilir.');
  });

  test('notesError: isteğe bağlı, ≤ 2000', () {
    expect(notesError(''), isNull);
    expect(notesError('a' * 2000), isNull);
    expect(notesError('a' * 2001), 'Not en fazla 2000 karakter olabilir.');
  });

  test('scheduledAtWarning: yalnız geçmişte uyarır', () {
    final now = DateTime(2026, 11, 12, 10);
    const message =
        'Bu tarih geçmişte. Geçmiş bir randevuyu kaydediyorsan sorun yok.';
    expect(scheduledAtWarning(DateTime(2026, 11, 12, 9, 59), now), message);
    expect(scheduledAtWarning(now, now), isNull);
    expect(scheduledAtWarning(DateTime(2026, 11, 13), now), isNull);
  });
}
