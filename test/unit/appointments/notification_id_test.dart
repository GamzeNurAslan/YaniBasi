import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/features/appointments/data/reminder_scheduler.dart';

void main() {
  const uuid = '3f2504e0-4f89-41d3-9a0c-0305e82c3301';

  test('aynı UUID aynı kimliği verir (AC-1)', () {
    expect(notificationIdFor(uuid), notificationIdFor(uuid));
  });

  test('farklı UUID farklı kimlik verir (AC-1)', () {
    expect(
      notificationIdFor(uuid),
      isNot(notificationIdFor('7c9e6679-7425-40de-944b-e07fc1f90ae7')),
    );
  });

  test('sonuç 31 bit sınırının içinde kalır (AC-1)', () {
    for (final id in [
      'ffffffff-ffff-ffff-ffff-ffffffffffff',
      '00000000-0000-0000-0000-000000000000',
      '80000000-0000-0000-0000-000000000000',
      uuid,
    ]) {
      final value = notificationIdFor(id);
      expect(value, inInclusiveRange(0, 0x7fffffff), reason: id);
    }
  });
}
