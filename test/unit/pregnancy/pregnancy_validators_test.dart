import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/core/dates/calendar_date.dart';
import 'package:yanibasi_app/features/pregnancy/domain/pregnancy_validators.dart';

void main() {
  final today = DateTime(2026, 10, 26);
  DateTime day(int offset) => CalendarDate.addDays(today, offset);

  group('lmpDateError', () {
    test('null', () => expect(lmpDateError(null, today: today), isNull));
    test('bugün', () => expect(lmpDateError(today, today: today), isNull));
    test('dün', () => expect(lmpDateError(day(-1), today: today), isNull));
    test('yarın', () {
      expect(
        lmpDateError(day(1), today: today),
        'Son adet tarihi bugünden sonra olamaz.',
      );
    });
    test('saat bilgisi gün karşılaştırmasını bozmaz', () {
      expect(
        lmpDateError(DateTime(2026, 10, 26, 23, 59), today: today),
        isNull,
      );
    });
  });

  group('lmpDateWarning', () {
    test('null', () => expect(lmpDateWarning(null, today: today), isNull));
    test('tam 300 gün', () {
      expect(lmpDateWarning(day(-300), today: today), isNull);
    });
    test('299 gün', () {
      expect(lmpDateWarning(day(-299), today: today), isNull);
    });
    test('301 gün', () {
      expect(
        lmpDateWarning(day(-301), today: today),
        'Bu tarih 42 haftadan eski. Lütfen kontrol et.',
      );
    });
  });

  group('doctorDueDateError', () {
    test('null', () => expect(doctorDueDateError(null, today: today), isNull));
    test('tam −28', () {
      expect(doctorDueDateError(day(-28), today: today), isNull);
    });
    test('−27', () {
      expect(doctorDueDateError(day(-27), today: today), isNull);
    });
    test('−29', () {
      expect(
        doctorDueDateError(day(-29), today: today),
        'Bu tarih çok eski, kontrol et.',
      );
    });
    test('tam +280', () {
      expect(doctorDueDateError(day(280), today: today), isNull);
    });
    test('+279', () {
      expect(doctorDueDateError(day(279), today: today), isNull);
    });
    test('+281', () {
      expect(
        doctorDueDateError(day(281), today: today),
        'Tahmini doğum tarihi en fazla 40 hafta sonrası olabilir.',
      );
    });
  });

  group('pregnancyDatesFormError', () {
    test('ikisi de boş', () {
      expect(
        pregnancyDatesFormError(),
        'Son adet tarihini ya da doktorunun verdiği tahmini doğum tarihini gir.',
      );
    });
    test('yalnızca SAT', () {
      expect(pregnancyDatesFormError(lmpDate: day(-30)), isNull);
    });
    test('yalnızca TDT', () {
      expect(pregnancyDatesFormError(doctorDueDate: day(200)), isNull);
    });
    test('TDT = SAT', () {
      expect(
        pregnancyDatesFormError(lmpDate: day(-30), doctorDueDate: day(-30)),
        'Tahmini doğum tarihi son adet tarihinden sonra olmalı.',
      );
    });
    test('TDT < SAT', () {
      expect(
        pregnancyDatesFormError(lmpDate: day(-30), doctorDueDate: day(-31)),
        'Tahmini doğum tarihi son adet tarihinden sonra olmalı.',
      );
    });
    test('TDT = SAT + 1', () {
      expect(
        pregnancyDatesFormError(lmpDate: day(-30), doctorDueDate: day(-29)),
        isNull,
      );
    });
  });
}
