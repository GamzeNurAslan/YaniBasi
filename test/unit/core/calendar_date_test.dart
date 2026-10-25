import 'package:flutter_test/flutter_test.dart';

import 'package:yanibasi_app/core/dates/calendar_date.dart';

void main() {
  group('CalendarDate', () {
    test('geçerli tarihi ayrıştırır', () {
      expect(CalendarDate.parse('2026-03-01'), DateTime(2026, 3, 1));
    });

    test('geçersiz tarihleri reddeder', () {
      for (final value in ['2026-3-1', '2026-02-30', '']) {
        expect(
          () => CalendarDate.parse(value),
          throwsA(isA<FormatException>()),
        );
      }
    });

    test('tarihi yyyy-MM-dd biçiminde formatlar', () {
      expect(CalendarDate.format(DateTime(2026, 1, 5, 23, 59)), '2026-01-05');
    });

    test('gün farkını hesaplar', () {
      expect(
        CalendarDate.daysBetween(DateTime(2028, 2, 28), DateTime(2028, 3, 1)),
        2,
      );
    });

    test('gün ekler', () {
      expect(
        CalendarDate.addDays(DateTime(2026, 1, 1), 280),
        DateTime(2026, 10, 8),
      );
    });
  });
}
