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

  /// Kaydeder. Kural kapalıdan açığa alınınca 30 dakikalık soğuma sıfırlanır
  /// (kullanıcının bilerek yaptığı bir işlem; YT-S4 bulgusu).
  Future<void> save(HeartRateAlertRule rule) async {
    final wasEnabled = state.value?.enabled ?? false;
    final store = ref.read(localStoreProvider);
    await store.write(_key, rule.toJsonString());
    if (rule.enabled && !wasEnabled) {
      await store.remove(alertLastKey(ref.read(currentUserIdProvider)));
      ref.invalidate(alertLastTriggeredProvider);
    }
    state = AsyncData(rule);
  }
}

final heartRateAlertRuleProvider =
    AsyncNotifierProvider<HeartRateAlertRuleController, HeartRateAlertRule>(
      HeartRateAlertRuleController.new,
    );

/// "Son uyarı" anının yerel anahtarı (kullanıcıya özel).
String alertLastKey(String? userId) => userKey(userId, 'hr_alert_last');

/// Son gerçek uyarı anı; soğumayı ayar ekranında göstermek için.
final alertLastTriggeredProvider = FutureProvider.autoDispose<DateTime?>((
  ref,
) async {
  final userId = ref.watch(currentUserIdProvider);
  final raw = await ref.read(localStoreProvider).read(alertLastKey(userId));
  return raw == null ? null : DateTime.tryParse(raw)?.toLocal();
});

/// Açık uyarı ekranı sayısı (deneme dahil). Ekran açıkken kontrol yapılmaz,
/// soğuma başlamaz ve ikinci bir uyarı açılmaz (YT-S4 bulgusu).
class OpenAlertScreensController extends Notifier<int> {
  @override
  int build() => 0;

  void opened() {
    if (ref.mounted) state = state + 1;
  }

  // Ekran ve kapsayıcı birlikte kapanırsa (çıkış) gecikmeli çağrı yok sayılır.
  void closed() {
    if (ref.mounted) state = state > 0 ? state - 1 : 0;
  }
}

final openAlertScreensProvider =
    NotifierProvider<OpenAlertScreensController, int>(
      OpenAlertScreensController.new,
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

  String _lastKey() => alertLastKey(_ref.read(currentUserIdProvider));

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
      // Güncel değer önce: `.future` kural değiştiği anda eski değeri
      // verebiliyor (YT-S4 bulgusu: anahtar açılınca kontrol "kapalı" görüyordu).
      final HeartRateAlertRule rule =
          _ref.read(heartRateAlertRuleProvider).value ??
          await _ref.read(heartRateAlertRuleProvider.future);
      if (!rule.isActive) return AlertDecision.inactive;
      // Uyarı ekranı (deneme ya da gerçek) açıkken değerlendirme yapılmaz.
      if (_ref.read(openAlertScreensProvider) > 0) {
        return AlertDecision.screenOpen;
      }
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
        _ref.invalidate(alertLastTriggeredProvider);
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
