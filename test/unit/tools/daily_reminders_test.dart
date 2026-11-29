import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/core/notifications/notification_ids.dart';
import 'package:yanibasi_app/features/appointments/data/reminder_scheduler.dart';
import 'package:yanibasi_app/features/tools/data/daily_reminder_scheduler.dart';
import 'package:yanibasi_app/features/tools/domain/daily_reminders.dart';

import '../../fake/fake_daily_notification_port.dart';

/// YT10: su ve vitamin hatırlatıcıları.
const on = DailyReminderSettings(waterOn: true, vitaminOn: true);

List<String> labels(List<ClockTime> t) => [for (final x in t) x.label];

void main() {
  group('saat listesi', () {
    test('varsayılan 09:00–21:00, 2 saatte bir', () {
      expect(labels(waterReminderTimes(on)), [
        '09:00',
        '11:00',
        '13:00',
        '15:00',
        '17:00',
        '19:00',
        '21:00',
      ]);
    });

    test('kapalıyken boş; vitamin kapalıyken null', () {
      const off = DailyReminderSettings();
      expect(waterReminderTimes(off), isEmpty);
      expect(vitaminReminderTime(off), isNull);
    });

    test('gece yarısını geçen sessiz aralık (22:00–08:00): sınırlar', () {
      const q = ClockTime(22, 0);
      const e = ClockTime(8, 0);
      // Başlangıç dahil, bitiş hariç.
      expect(isQuietTime(const ClockTime(22, 0), q, e), isTrue);
      expect(isQuietTime(const ClockTime(23, 30), q, e), isTrue);
      expect(isQuietTime(const ClockTime(0, 0), q, e), isTrue);
      expect(isQuietTime(const ClockTime(7, 59), q, e), isTrue);
      expect(isQuietTime(const ClockTime(8, 0), q, e), isFalse);
      expect(isQuietTime(const ClockTime(21, 59), q, e), isFalse);
    });

    test('sessiz saatteki su zamanları çıkarılır', () {
      final s = on.copyWith(
        waterStart: const ClockTime(6, 0),
        waterEnd: const ClockTime(23, 0),
        waterIntervalHours: 3,
      );
      expect(labels(waterReminderTimes(s)), [
        '09:00',
        '12:00',
        '15:00',
        '18:00',
        '21:00',
      ]);
    });

    test('gün içi sessiz aralık (13:00–15:00) ve eşit uçlar', () {
      final s = on.copyWith(
        quietStart: const ClockTime(13, 0),
        quietEnd: const ClockTime(15, 0),
      );
      expect(labels(waterReminderTimes(s)), contains('15:00'));
      expect(labels(waterReminderTimes(s)), isNot(contains('13:00')));
      expect(
        isQuietTime(
          const ClockTime(3, 0),
          const ClockTime(5, 0),
          const ClockTime(5, 0),
        ),
        isFalse,
      );
    });

    test('vitamin sessiz saatteyse kurulmaz', () {
      expect(
        vitaminReminderTime(on.copyWith(vitaminAt: const ClockTime(23, 0))),
        isNull,
      );
      expect(vitaminReminderTime(on), const ClockTime(9, 0));
    });

    test('sonraki hatırlatma; gün bittiyse yarının ilk saati', () {
      expect(
        nextWaterReminder(on, DateTime(2026, 11, 30, 10, 15))?.label,
        '11:00',
      );
      expect(nextWaterReminder(on, DateTime(2026, 11, 30, 22))?.label, '09:00');
    });
  });

  group('JSON geri uyumu', () {
    test('boş, bozuk ya da eski JSON varsayılana düşer', () {
      for (final raw in [null, '', 'x{', '[]', '{}']) {
        final s = DailyReminderSettings.fromJsonString(raw);
        expect(s.waterOn, isFalse);
        expect(s.waterStart, const ClockTime(9, 0));
        expect(s.quietStart, const ClockTime(22, 0));
      }
    });

    test('geçersiz alanlar tek tek varsayılana düşer', () {
      final s = DailyReminderSettings.fromJsonString(
        '{"waterOn":true,"waterStart":"25:00","waterInterval":7,'
        '"vitaminAt":"08:30"}',
      );
      expect(s.waterOn, isTrue);
      expect(s.waterStart, const ClockTime(9, 0));
      expect(s.waterIntervalHours, 2);
      expect(s.vitaminAt, const ClockTime(8, 30));
    });

    test('gidip gelir', () {
      final s = on.copyWith(
        waterIntervalHours: 3,
        quietEnd: const ClockTime(7, 30),
      );
      final back = DailyReminderSettings.fromJsonString(s.toJsonString());
      expect(back.toJsonString(), s.toJsonString());
    });

    test('vitamin kaydı: bugün aldım, 7 gün şeridi, bozuk JSON', () {
      final today = DateTime(2026, 11, 30);
      final log = const VitaminLog().toggle('2026-11-30').toggle('2026-11-28');
      final week = log.last7(today);
      expect(week.length, 7);
      expect(week.first.day, DateTime(2026, 11, 24));
      expect(
        [for (final d in week) d.taken],
        [false, false, false, false, true, false, true],
      );
      final back = VitaminLog.fromJsonString(log.toJsonString());
      expect(back.takenOn('2026-11-30'), isTrue);
      expect(back.toggle('2026-11-30').takenOn('2026-11-30'), isFalse);
      expect(VitaminLog.fromJsonString('{"a":1}').dates, isEmpty);
      expect(VitaminLog.fromJsonString('["x","2026-01-01"]').dates, {
        '2026-01-01',
      });
    });
  });

  group('kimlik aralığı ve zamanlayıcı', () {
    test('randevu kimliği günlük aralığa düşerse kaydırılır', () {
      // 0x000dbba0 = 900000: günlük aralığın başı.
      final id = notificationIdFor('000dbba0-0000-0000-0000-000000000000');
      expect(isDailyReminderId(id), isFalse);
      expect(
        notificationIdFor('abcdef01-0000-0000-0000-000000000000'),
        0xabcdef01 & 0x7fffffff,
      );
    });

    test('randevu yeniden kurulurken günlük hatırlatmalar iptal edilmez', () {
      expect(
        appointmentIdsToCancel([
          5,
          waterReminderId(0),
          vitaminReminderId,
          1234,
        ]),
        [5, 1234],
      );
    });

    test('su ve vitamin doğru kimliklerle, nötr metinle kurulur', () async {
      final port = FakeDailyNotificationPort();
      await DailyReminderScheduler(port).apply(on);
      expect(
        port.pending.keys,
        containsAll([
          for (var i = 0; i < 7; i++) waterReminderId(i),
          vitaminReminderId,
        ]),
      );
      expect(port.pending.keys.every(isDailyReminderId), isTrue);
      for (final p in port.pending.values) {
        expect(p.title, 'Yanıbaşı');
        expect(p.body.toLowerCase(), isNot(contains('vitamin')));
        expect(p.body.toLowerCase(), isNot(contains('gebelik')));
      }
      expect(port.pending[vitaminReminderId]?.body, 'Günlük hatırlatman var');
      expect(port.pending[waterReminderId(0)]?.body, 'Su içme hatırlatman');
    });

    test(
      'ayar değişince önce aralık iptal edilir; randevu bildirimi kalır',
      () async {
        final port = FakeDailyNotificationPort();
        // Bekleyen bir randevu hatırlatması.
        port.pending[1234] = (
          time: const ClockTime(10, 0),
          title: 'Yanıbaşı',
          body: 'Yaklaşan randevun var',
        );
        final scheduler = DailyReminderScheduler(port);
        await scheduler.apply(on);
        await scheduler.apply(const DailyReminderSettings());
        expect(port.pending.keys, [1234]);
        expect(port.cancelled.every(isDailyReminderId), isTrue);
      },
    );
  });
}
