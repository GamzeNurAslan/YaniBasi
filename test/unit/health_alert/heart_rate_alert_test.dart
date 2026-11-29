import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/features/health_alert/domain/heart_rate_alert.dart';

/// YT-S1 (kural, doğrulama, JSON, mesaj) ve YT-S2 (değerlendirme sözleşmesi).
const rule = HeartRateAlertRule(enabled: true, thresholdBpm: 120, minutes: 10);
final now = DateTime(2026, 11, 30, 18, 0);

/// [now]'dan geriye dakika → bpm.
List<HeartRateSample> s(Map<int, double> minutesAgoToBpm) => [
  for (final e in minutesAgoToBpm.entries)
    HeartRateSample(now.subtract(Duration(minutes: e.key)), e.value),
];

void main() {
  group('YT-S2 değerlendirme', () {
    test('boş liste → yeterli veri yok', () {
      expect(
        evaluateHeartRateAlert([], rule, now),
        AlertDecision.notEnoughData,
      );
    });

    test('2 örnek → yeterli veri yok', () {
      expect(
        evaluateHeartRateAlert(s({9: 130, 1: 131}), rule, now),
        AlertDecision.notEnoughData,
      );
    });

    test('hepsi yüksek ama kapsam %50 → tetiklemez', () {
      expect(
        evaluateHeartRateAlert(s({5: 130, 3: 131, 0: 132}), rule, now),
        AlertDecision.notEnoughData,
      );
    });

    test('hepsi yüksek, kapsam %90 → tetikler', () {
      expect(
        evaluateHeartRateAlert(s({9: 130, 5: 131, 0: 132}), rule, now),
        AlertDecision.trigger,
      );
    });

    test('biri sınıra eşit → tetiklemez', () {
      expect(
        evaluateHeartRateAlert(s({9: 130, 5: 120, 0: 132}), rule, now),
        AlertDecision.belowThreshold,
      );
    });

    test('biri düşük → tetiklemez', () {
      expect(
        evaluateHeartRateAlert(s({9: 130, 5: 90, 0: 132}), rule, now),
        AlertDecision.belowThreshold,
      );
    });

    test('pencere dışı yüksek örnekler sayılmaz', () {
      expect(
        evaluateHeartRateAlert(s({30: 150, 20: 150, 0: 132}), rule, now),
        AlertDecision.notEnoughData,
      );
    });

    test('30 dk soğuma; sonrasında yeniden tetikler', () {
      final high = s({9: 130, 5: 131, 0: 132});
      expect(
        evaluateHeartRateAlert(
          high,
          rule,
          now,
          lastTriggeredAt: now.subtract(const Duration(minutes: 29)),
        ),
        AlertDecision.coolingDown,
      );
      expect(
        evaluateHeartRateAlert(
          high,
          rule,
          now,
          lastTriggeredAt: now.subtract(const Duration(minutes: 30)),
        ),
        AlertDecision.trigger,
      );
    });

    test('enabled: false ya da eksik kural → etkin değil', () {
      final high = s({9: 130, 5: 131, 0: 132});
      expect(
        evaluateHeartRateAlert(
          high,
          const HeartRateAlertRule(thresholdBpm: 120, minutes: 10),
          now,
        ),
        AlertDecision.inactive,
      );
      expect(
        evaluateHeartRateAlert(
          high,
          const HeartRateAlertRule(enabled: true, thresholdBpm: 120),
          now,
        ),
        AlertDecision.inactive,
      );
    });

    test('saat dilimi: UTC örnekler yerel an ile doğru pencerede', () {
      final local = DateTime(2026, 11, 30, 18, 0);
      final utc = [
        for (final m in [9, 5, 0])
          HeartRateSample(local.subtract(Duration(minutes: m)).toUtc(), 130),
      ];
      expect(evaluateHeartRateAlert(utc, rule, local), AlertDecision.trigger);
    });
  });

  group('YT-S1 kural', () {
    test('doğrulama sınırları: nabız 59/60/220/221, dakika 4/5/60/61', () {
      expect(HeartRateAlertRule.thresholdError(59), isNotNull);
      expect(HeartRateAlertRule.thresholdError(60), isNull);
      expect(HeartRateAlertRule.thresholdError(220), isNull);
      expect(HeartRateAlertRule.thresholdError(221), isNotNull);
      expect(HeartRateAlertRule.minutesError(4), isNotNull);
      expect(HeartRateAlertRule.minutesError(5), isNull);
      expect(HeartRateAlertRule.minutesError(60), isNull);
      expect(HeartRateAlertRule.minutesError(61), isNotNull);
      expect(HeartRateAlertRule.thresholdError(null), isNotNull);
    });

    test('varsayılan boş ve kapalı: uygulama değer önermez', () {
      const r = HeartRateAlertRule();
      expect(r.enabled, isFalse);
      expect(r.thresholdBpm, isNull);
      expect(r.minutes, isNull);
      expect(r.isActive, isFalse);
    });

    test('JSON geri uyumu: boş, bozuk, aralık dışı', () {
      for (final raw in [null, '', 'x{', '[]', '{}']) {
        expect(HeartRateAlertRule.fromJsonString(raw).isActive, isFalse);
      }
      final bad = HeartRateAlertRule.fromJsonString(
        '{"enabled":true,"thresholdBpm":300,"minutes":10}',
      );
      expect(bad.thresholdBpm, isNull);
      expect(bad.enabled, isFalse);
      final back = HeartRateAlertRule.fromJsonString(rule.toJsonString());
      expect(back.isActive, isTrue);
      expect(back.thresholdBpm, 120);
      expect(back.minutes, 10);
    });

    test('mesaj: değer ve konum yok, ad eksiz', () {
      final m = alertMessage(minutes: 10, userName: 'Ayşe');
      expect(
        m,
        'Saatindeki nabız ölçümü 10 dakikadır belirlediği sınırın üzerinde. '
        'Ulaşmayı dene. (Yanıbaşı, Ayşe)',
      );
      expect(m, isNot(contains('120')));
      expect(m, isNot(contains("'")));
      expect(alertMessage(minutes: 5), endsWith('(Yanıbaşı)'));
    });
  });
}
