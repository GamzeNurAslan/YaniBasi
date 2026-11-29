import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/features/tools/domain/breathing_pattern.dart';
import 'package:yanibasi_app/features/tools/domain/contraction_timer.dart';
import 'package:yanibasi_app/features/tools/domain/kick_counter.dart';

void main() {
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
