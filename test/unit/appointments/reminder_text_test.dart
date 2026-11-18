import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:yanibasi_app/features/appointments/domain/reminder_text.dart';

void main() {
  setUpAll(() => initializeDateFormatting('tr_TR'));

  test('başlık ve gövde biçimi (AC-1)', () {
    expect(reminderTitle(), 'Yanıbaşı');
    expect(
      reminderBody(DateTime(2026, 11, 12, 14)),
      'Yaklaşan randevun var: 14:00',
    );
    expect(
      reminderBody(DateTime(2026, 11, 12, 9, 5)),
      'Yaklaşan randevun var: 09:05',
    );
  });

  test('gövde: sabit önek + saat; başka içerik yok (AC-2)', () {
    for (final at in [
      DateTime(2026, 1, 1, 0, 0),
      DateTime(2027, 5, 3, 23, 59),
    ]) {
      final body = reminderBody(at);
      expect(body, matches(RegExp(r'^Yaklaşan randevun var: \d{2}:\d{2}$')));
    }
  });
}
