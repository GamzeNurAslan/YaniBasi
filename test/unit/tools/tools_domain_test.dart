import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/features/tools/domain/breathing_pattern.dart';
import 'package:yanibasi_app/features/tools/domain/contraction_timer.dart';
import 'package:yanibasi_app/features/tools/domain/kick_counter.dart';
import 'package:yanibasi_app/features/tools/domain/local_models.dart';

void main() {
  group('acil kişi yakınlığı', yakinlikTestleri);
  group('tekme saatleri', tekmeSaatleriTestleri);
  final t0 = DateTime(2026, 11, 29, 10);

  group('ContractionTimerState', () {
    test('başlat ve bitir bir kayıt üretir', () {
      final s = const ContractionTimerState()
          .start(t0)
          .stop(t0.add(const Duration(seconds: 45)));
      expect(s.isRunning, isFalse);
      expect(s.records, hasLength(1));
      expect(s.records.single.duration, const Duration(seconds: 45));
    });

    test(
      'çalışırken ikinci start yok sayılır, çalışmıyorken stop yok sayılır',
      () {
        final running = const ContractionTimerState().start(t0);
        expect(
          running.start(t0.add(const Duration(seconds: 5))).activeStart,
          t0,
        );
        final idle = const ContractionTimerState();
        expect(idle.stop(t0).records, isEmpty);
      },
    );

    test('aralık başlangıçtan başlangıca hesaplanır', () {
      var s = const ContractionTimerState();
      s = s.start(t0).stop(t0.add(const Duration(seconds: 30)));
      final t1 = t0.add(const Duration(minutes: 5));
      s = s.start(t1).stop(t1.add(const Duration(seconds: 50)));
      expect(s.intervalBefore(0), isNull);
      expect(s.intervalBefore(1), const Duration(minutes: 5));
      expect(s.averageDuration, const Duration(seconds: 40));
      expect(s.averageInterval, const Duration(minutes: 5));
    });

    test('tek kayıtta ortalama aralık yok; sıfırla her şeyi siler', () {
      final s = const ContractionTimerState()
          .start(t0)
          .stop(t0.add(const Duration(seconds: 20)));
      expect(s.averageInterval, isNull);
      expect(s.reset().records, isEmpty);
      expect(const ContractionTimerState().averageDuration, isNull);
    });

    test('süre metni', () {
      expect(formatShortDuration(const Duration(seconds: 7)), '7 sn');
      expect(formatShortDuration(const Duration(seconds: 185)), '3:05');
    });
  });

  group('KickCounterState', () {
    test('ilk tekme süreyi başlatır, sayı artar', () {
      final s = const KickCounterState()
          .add(t0)
          .add(t0.add(const Duration(minutes: 1)));
      expect(s.count, 2);
      expect(s.startedAt, t0);
      expect(
        s.elapsed(t0.add(const Duration(minutes: 2))),
        const Duration(minutes: 2),
      );
    });

    test('geri al ve sıfırla', () {
      final two = const KickCounterState().add(t0).add(t0);
      expect(two.undo().count, 1);
      expect(two.undo().undo().count, 0);
      expect(two.undo().undo().startedAt, isNull);
      expect(two.reset().count, 0);
      expect(const KickCounterState().elapsed(t0), isNull);
    });

    test('saat biçimi', () {
      expect(formatClock(const Duration(seconds: 307)), '05:07');
    });
  });

  group('BreathingPattern', () {
    test('aşamalar 4-4-6 sırasıyla', () {
      expect(
        BreathingPattern.phaseAt(const Duration(seconds: 1)),
        BreathingPhase.inhale,
      );
      expect(
        BreathingPattern.phaseAt(const Duration(seconds: 5)),
        BreathingPhase.hold,
      );
      expect(
        BreathingPattern.phaseAt(const Duration(seconds: 9)),
        BreathingPhase.exhale,
      );
      expect(
        BreathingPattern.phaseAt(const Duration(seconds: 15)),
        BreathingPhase.inhale,
      );
    });

    test('ölçek 0 ile 1 arasındadır, tutarken 1', () {
      expect(BreathingPattern.scaleAt(Duration.zero), 0);
      expect(BreathingPattern.scaleAt(const Duration(seconds: 2)), 0.5);
      expect(BreathingPattern.scaleAt(const Duration(seconds: 6)), 1);
      expect(BreathingPattern.scaleAt(const Duration(seconds: 11)), 0.5);
    });
  });

  group('saklama (M7.11)', () {
    test('kasılma geçmişi JSON gidiş dönüş; bozuk veri boş', () {
      final s = const ContractionTimerState()
          .start(t0)
          .stop(t0.add(const Duration(seconds: 40)));
      final back = ContractionTimerState.fromJsonString(s.toJsonString());
      expect(back.records, hasLength(1));
      expect(back.records.single.duration, const Duration(seconds: 40));
      expect(back.records.single.start, t0);
      expect(ContractionTimerState.fromJsonString('x{').records, isEmpty);
      expect(ContractionTimerState.fromJsonString(null).records, isEmpty);
      expect(ContractionTimerState.fromJsonString('{"a":1}').records, isEmpty);
    });

    test('tekme sayısı yalnızca aynı gün geçerli', () {
      final s = const KickCounterState().add(t0).add(t0);
      final raw = s.toJsonString();
      final same = KickCounterState.fromJsonString(
        raw,
        now: t0.add(const Duration(hours: 5)),
      );
      expect(same.count, 2);
      final next = KickCounterState.fromJsonString(
        raw,
        now: t0.add(const Duration(days: 1)),
      );
      expect(next.count, 0);
      expect(KickCounterState.fromJsonString('x{', now: t0).count, 0);
      expect(KickCounterState.fromJsonString(null, now: t0).count, 0);
    });
  });
}

/// YT6.1 tekme zaman şeridi (onay: Büşra Tıraş, 2026-11-29).
void tekmeSaatleriTestleri() {
  final now = DateTime(2026, 11, 29, 18);

  test(
    'eski kayıt (tekme saatsiz) sorunsuz açılır: sayı korunur, saat boş',
    () {
      const old = '{"count":5,"startedAt":"2026-11-29T17:30:00.000"}';
      final s = KickCounterState.fromJsonString(old, now: now);
      expect(s.count, 5);
      expect(s.startedAt, DateTime(2026, 11, 29, 17, 30));
      expect(s.kicks, isEmpty);
      // Eski kayıtla devam edilir: yeni tekmenin saati tutulur.
      final next = s.add(now);
      expect(next.count, 6);
      expect(next.kicks, [now]);
    },
  );

  test('yeni kayıt gidip gelir; saatler sırayla', () {
    final t1 = DateTime(2026, 11, 29, 17, 30);
    final t2 = DateTime(2026, 11, 29, 17, 45);
    final s = const KickCounterState().add(t1).add(t2);
    final back = KickCounterState.fromJsonString(s.toJsonString(), now: now);
    expect(back.count, 2);
    expect(back.kicks, [t1, t2]);
  });

  test('bozuk ya da başka güne ait saatler atılır, sayı korunur', () {
    const raw =
        '{"count":3,"startedAt":"2026-11-29T09:00:00.000",'
        '"kicks":["x",5,"2026-11-28T23:00:00.000","2026-11-29T09:00:00.000"]}';
    final s = KickCounterState.fromJsonString(raw, now: now);
    expect(s.count, 3);
    expect(s.kicks, [DateTime(2026, 11, 29, 9)]);
    const notList =
        '{"count":2,"startedAt":"2026-11-29T09:00:00.000","kicks":"a"}';
    expect(KickCounterState.fromJsonString(notList, now: now).kicks, isEmpty);
  });

  test('geri al son saati siler; saatsiz tekmeler varken liste değişmez', () {
    final t1 = DateTime(2026, 11, 29, 17);
    final full = const KickCounterState().add(t1).add(now);
    expect(full.undo().kicks, [t1]);
    final mixed = KickCounterState(count: 3, startedAt: t1, kicks: [now]);
    expect(mixed.undo().count, 2);
    expect(mixed.undo().kicks, [now]);
    expect(full.reset().kicks, isEmpty);
  });
}

/// YT6.2 acil kişi yakınlığı (eski kayıt uyumu, plan §5.6-1).
void yakinlikTestleri() {
  test('eski JSON (relation yok) okunur, kayıt kaybolmaz', () {
    final c = EmergencyContact.tryFromJson(
      '{"name":"Mehmet","phone":"0532 123 45 67"}',
    );
    expect(c?.name, 'Mehmet');
    expect(c?.relation, isNull);
    expect(c?.callLabel, 'Mehmet kişisini ara');
  });

  test('yeni JSON gidip gelir', () {
    const c = EmergencyContact(
      name: 'Mehmet',
      phone: '05321234567',
      relation: 'Eşim',
    );
    final back = EmergencyContact.tryFromJson(c.toJsonString());
    expect(back?.relation, 'Eşim');
    expect(back?.callLabel, 'Mehmet kişisini ara · eşim');
  });

  test(
    'boş ya da bilinmeyen yakınlık yok sayılır; "Diğer" etikete eklenmez',
    () {
      expect(
        EmergencyContact.tryFromJson(
          '{"name":"A","phone":"1234567","relation":""}',
        )?.relation,
        isNull,
      );
      expect(
        EmergencyContact.tryFromJson(
          '{"name":"A","phone":"1234567","relation":"Komşum"}',
        )?.relation,
        isNull,
      );
      const other = EmergencyContact(name: 'A', phone: '1', relation: 'Diğer');
      expect(other.callLabel, 'A kişisini ara');
      // Relation'sız kayıt JSON'a anahtar yazmaz (eski sürümle aynı biçim).
      expect(
        const EmergencyContact(name: 'A', phone: '1').toJsonString(),
        '{"name":"A","phone":"1"}',
      );
    },
  );
}
