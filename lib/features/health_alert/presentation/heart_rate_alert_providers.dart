import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/local_store.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../../../core/time/clock.dart';
import '../../health_import/data/health_connect_data_source.dart';
import '../../health_import/domain/health_point.dart';
import '../domain/heart_rate_alert.dart';

/// Uyarı kuralı (YT-S1): yalnızca bu telefonda, kullanıcıya özel anahtarla.
class HeartRateAlertRuleController extends AsyncNotifier<HeartRateAlertRule> {
  String get _key => userKey(ref.watch(currentUserIdProvider), 'hr_alert_rule');

  @override
  FutureOr<HeartRateAlertRule> build() async =>
      HeartRateAlertRule.fromJsonString(
        await ref.read(localStoreProvider).read(_key),
      );

  Future<void> save(HeartRateAlertRule rule) async {
    await ref.read(localStoreProvider).write(_key, rule.toJsonString());
    state = AsyncData(rule);
  }
}

final heartRateAlertRuleProvider =
    AsyncNotifierProvider<HeartRateAlertRuleController, HeartRateAlertRule>(
      HeartRateAlertRuleController.new,
    );

/// Ekranda gösterilmeyi bekleyen uyarı (izleyici `/uyari`'yı açar ve sıfırlar).
class PendingAlertController extends Notifier<bool> {
  @override
  bool build() {
    ref.watch(currentUserIdProvider);
    return false;
  }

  void raise() => state = true;
  void clear() => state = false;
}

final pendingAlertProvider = NotifierProvider<PendingAlertController, bool>(
  PendingAlertController.new,
);

/// Nabzı okur, kuralı değerlendirir; tetiklenirse son tetikleme anını yerelde
/// yazar ve uyarıyı bekleyen yapar. İzin **istemez**; okunamazsa sessiz geçer.
/// Nabız değerleri saklanmaz, loglanmaz (YT-S3 adım 5).
class HeartRateAlertChecker {
  HeartRateAlertChecker(this._ref);

  final Ref _ref;
  bool _running = false;

  String _lastKey() =>
      userKey(_ref.read(currentUserIdProvider), 'hr_alert_last');

  Future<DateTime?> lastTriggeredAt() async {
    final raw = await _ref.read(localStoreProvider).read(_lastKey());
    return raw == null ? null : DateTime.tryParse(raw)?.toLocal();
  }

  Future<AlertDecision> check() async {
    if (_running) return AlertDecision.inactive;
    _running = true;
    try {
      if (_ref.read(currentUserIdProvider) == null) {
        return AlertDecision.inactive;
      }
      final rule = await _ref.read(heartRateAlertRuleProvider.future);
      if (!rule.isActive) return AlertDecision.inactive;
      final now = _ref.read(clockProvider).now();
      final source = _ref.read(healthConnectDataSourceProvider);
      List<HealthPoint> points;
      try {
        points = await source.readPoints(
          from: now.subtract(Duration(minutes: rule.minutes! + 5)),
          to: now,
        );
      } catch (_) {
        return AlertDecision.notEnoughData;
      }
      final samples = [
        for (final p in points)
          if (p.kind == HealthPointKind.heartRate ||
              p.kind == HealthPointKind.restingHeartRate)
            HeartRateSample(p.at, p.value),
      ];
      final decision = evaluateHeartRateAlert(
        samples,
        rule,
        now,
        lastTriggeredAt: await lastTriggeredAt(),
      );
      if (decision == AlertDecision.trigger) {
        await _ref
            .read(localStoreProvider)
            .write(_lastKey(), now.toUtc().toIso8601String());
        _ref.read(pendingAlertProvider.notifier).raise();
      }
      return decision;
    } finally {
      _running = false;
    }
  }
}

final heartRateAlertCheckerProvider = Provider<HeartRateAlertChecker>(
  HeartRateAlertChecker.new,
);
