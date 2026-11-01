import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/features/appointments/domain/reminder_time.dart';

void main() {
  final scheduledAt = DateTime(2026, 11, 10, 12);
  final now = DateTime(2026, 11, 10, 9);

  test('offset null ise null döner', () {
    expect(
      reminderTimeFor(
        scheduledAt: scheduledAt,
        offsetMinutes: null,
        isPlanned: true,
        now: now,
      ),
      isNull,
    );
  });

  test('randevu planned değilse null döner', () {
    expect(
      reminderTimeFor(
        scheduledAt: scheduledAt,
        offsetMinutes: 60,
        isPlanned: false,
        now: now,
      ),
      isNull,
    );
  });

  test('negatif offset null döner', () {
    expect(
      reminderTimeFor(
        scheduledAt: scheduledAt,
        offsetMinutes: -1,
        isPlanned: true,
        now: now,
      ),
      isNull,
    );
  });

  test('10080 dakikadan büyük offset null döner', () {
    expect(
      reminderTimeFor(
        scheduledAt: scheduledAt,
        offsetMinutes: 10081,
        isPlanned: true,
        now: now,
      ),
      isNull,
    );
  });

  test('geçerli durumda hatırlatma zamanı hesaplanır', () {
    expect(
      reminderTimeFor(
        scheduledAt: scheduledAt,
        offsetMinutes: 60,
        isPlanned: true,
        now: now,
      ),
      DateTime(2026, 11, 10, 11),
    );
  });

  test('hesaplanan zaman now ile aynıysa null döner', () {
    expect(
      reminderTimeFor(
        scheduledAt: DateTime(2026, 11, 10, 11),
        offsetMinutes: 120,
        isPlanned: true,
        now: now,
      ),
      isNull,
    );
  });

  test('hesaplanan zaman now öncesindeyse null döner', () {
    expect(
      reminderTimeFor(
        scheduledAt: DateTime(2026, 11, 10, 10),
        offsetMinutes: 120,
        isPlanned: true,
        now: now,
      ),
      isNull,
    );
  });

  test('UTC ve yerel DateTime aynı anı üretir', () {
    final utcScheduled = DateTime.utc(2026, 11, 10, 12);
    final utcNow = DateTime.utc(2026, 11, 10, 9);

    final utcResult = reminderTimeFor(
      scheduledAt: utcScheduled,
      offsetMinutes: 60,
      isPlanned: true,
      now: utcNow,
    );

    final localResult = reminderTimeFor(
      scheduledAt: utcScheduled.toLocal(),
      offsetMinutes: 60,
      isPlanned: true,
      now: utcNow.toLocal(),
    );

    expect(
      localResult?.microsecondsSinceEpoch,
      utcResult?.microsecondsSinceEpoch,
    );
  });

  test('seçenekler ve etiketler aynı dosyadadır', () {
    expect(reminderOffsetOptions, [null, 60, 1440, 2880]);
    expect(reminderOffsetLabel(null), 'Yok');
    expect(reminderOffsetLabel(60), '1 saat önce');
    expect(reminderOffsetLabel(1440), '1 gün önce');
    expect(reminderOffsetLabel(2880), '2 gün önce');
  });
}
