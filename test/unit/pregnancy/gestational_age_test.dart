import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/core/dates/calendar_date.dart';
import 'package:yanibasi_app/features/pregnancy/domain/gestational_age.dart';

DateTime d(String s) => CalendarDate.parse(s);

/// Verilen gaDays için bugünü, TDT 2026-10-08 olacak şekilde seçer.
GestationalAge atGa(int gaDays) {
  final edd = d('2026-10-08');
  return calculateGestationalAge(
    doctorDueDate: edd,
    today: CalendarDate.addDays(edd, gaDays - 280),
  );
}

void main() {
  test('yalnızca SAT: TDT SAT+280, 0+0, trimester 1', () {
    final ga = calculateGestationalAge(
      lmpDate: d('2026-01-01'),
      today: d('2026-01-01'),
    );
    expect(CalendarDate.format(ga.edd), '2026-10-08');
    expect(ga.eddSource, EddSource.lmp);
    expect(ga.weeks, 0);
    expect(ga.days, 0);
    expect(ga.trimester, 1);
    expect(ga.gaDays, 0);
  });

  test('artık yıl: SAT 2027-06-01 → TDT 2028-03-07', () {
    final ga = calculateGestationalAge(
      lmpDate: d('2027-06-01'),
      today: d('2027-06-01'),
    );
    expect(CalendarDate.format(ga.edd), '2028-03-07');
  });

  test('doktor TDT\'si öncelikli', () {
    final ga = calculateGestationalAge(
      lmpDate: d('2026-01-01'),
      doctorDueDate: d('2026-10-20'),
      today: d('2026-06-01'),
    );
    expect(CalendarDate.format(ga.edd), '2026-10-20');
    expect(ga.eddSource, EddSource.doctor);
  });

  test('trimester sınırları 97/98/195/196 → 1/2/2/3', () {
    expect(atGa(97).trimester, 1);
    expect(atGa(98).trimester, 2);
    expect(atGa(195).trimester, 2);
    expect(atGa(196).trimester, 3);
  });

  test('TDT günü: 40+0 ve kalan 0', () {
    final ga = atGa(280);
    expect(ga.weeks, 40);
    expect(ga.days, 0);
    expect(ga.daysToEdd, 0);
    expect(ga.isPastDue, isFalse);
  });

  test('TDT+3: 40+3, geçmiş, daysToEdd -3', () {
    final ga = atGa(283);
    expect(ga.weeks, 40);
    expect(ga.days, 3);
    expect(ga.daysToEdd, -3);
    expect(ga.isPastDue, isTrue);
  });

  test('42 hafta sınırı: gaDays 294 false, 295 true', () {
    expect(atGa(294).isBeyond42Weeks, isFalse);
    expect(atGa(295).isBeyond42Weeks, isTrue);
  });

  test('negatif gaDays: weeks ve days 0', () {
    final ga = atGa(-5);
    expect(ga.gaDays, -5);
    expect(ga.weeks, 0);
    expect(ga.days, 0);
    expect(ga.trimester, 1);
  });

  test('today 00:30 ve 23:30 aynı sonucu verir', () {
    GestationalAge at(DateTime t) =>
        calculateGestationalAge(lmpDate: d('2026-01-01'), today: t);
    final a = at(DateTime(2026, 5, 10, 0, 30));
    final b = at(DateTime(2026, 5, 10, 23, 30));
    expect(a.gaDays, b.gaDays);
    expect(a.daysToEdd, b.daysToEdd);
  });

  test('yaz saati geçiş gününde gün farkı kaymaz', () {
    // Europe/İstanbul 2016'dan beri sabit; yine de geçiş günleri denenir.
    for (final day in ['2026-03-29', '2026-10-25', '2026-03-08']) {
      final ga = calculateGestationalAge(
        doctorDueDate: CalendarDate.addDays(d(day), 100),
        today: DateTime.parse('${day}T00:30:00'),
      );
      expect(ga.daysToEdd, 100, reason: day);
    }
  });

  test('hafta+gün: gaDays 100 → 14+2', () {
    final ga = atGa(100);
    expect(ga.weeks, 14);
    expect(ga.days, 2);
  });

  test('pregnancyStart TDT-280', () {
    final ga = atGa(0);
    expect(CalendarDate.format(ga.pregnancyStart), '2026-01-01');
  });

  test('ikisi de null → ArgumentError', () {
    expect(
      () => calculateGestationalAge(today: d('2026-01-01')),
      throwsArgumentError,
    );
  });
}
