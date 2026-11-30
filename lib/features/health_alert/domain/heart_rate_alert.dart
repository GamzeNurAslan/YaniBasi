import 'dart:convert';

/// "Yakınına haber ver" kuralı (YT-S1, seçenek A). Eşik ve süreyi kullanıcı
/// yazar; alanlar boş başlar, uygulama değer önermez. Yalnızca bu telefonda.
class HeartRateAlertRule {
  const HeartRateAlertRule({
    this.enabled = false,
    this.thresholdBpm,
    this.minutes,
  });

  /// Elle nabız girişiyle tutarlı aralık (`measurement_limits`: 30–220;
  /// uyarı için alt sınır 60).
  static const minBpm = 60;
  static const maxBpm = 220;
  static const minMinutes = 5;
  static const maxMinutes = 60;

  final bool enabled;
  final int? thresholdBpm;
  final int? minutes;

  /// İki değer de dolu ve aralıkta.
  bool get isComplete =>
      thresholdError(thresholdBpm) == null && minutesError(minutes) == null;

  /// Açık ve eksiksiz: izleme yalnızca o zaman çalışır.
  bool get isActive => enabled && isComplete;

  static String? thresholdError(int? v) {
    if (v == null) return 'Nabız sınırını yaz.';
    if (v < minBpm || v > maxBpm) return '$minBpm ile $maxBpm arasında olmalı.';
    return null;
  }

  static String? minutesError(int? v) {
    if (v == null) return 'Süreyi yaz.';
    if (v < minMinutes || v > maxMinutes) {
      return '$minMinutes ile $maxMinutes dakika arasında olmalı.';
    }
    return null;
  }

  String toJsonString() => jsonEncode({
    'enabled': enabled,
    'thresholdBpm': thresholdBpm,
    'minutes': minutes,
  });

  /// Bozuk ya da eski JSON güvenle kapalı/boş kurala düşer; aralık dışı
  /// değerler atılır ve kural kapanır.
  static HeartRateAlertRule fromJsonString(String? raw) {
    if (raw == null || raw.isEmpty) return const HeartRateAlertRule();
    try {
      final map = jsonDecode(raw);
      if (map is! Map) return const HeartRateAlertRule();
      int? valid(Object? v, String? Function(int?) check) =>
          v is int && check(v) == null ? v : null;
      final bpm = valid(map['thresholdBpm'], thresholdError);
      final min = valid(map['minutes'], minutesError);
      return HeartRateAlertRule(
        enabled: map['enabled'] == true && bpm != null && min != null,
        thresholdBpm: bpm,
        minutes: min,
      );
    } on FormatException {
      return const HeartRateAlertRule();
    }
  }
}

/// Tek nabız örneği (an + atım/dk). Değer saklanmaz, loglanmaz.
class HeartRateSample {
  const HeartRateSample(this.at, this.bpm);

  final DateTime at;
  final double bpm;
}

enum AlertDecision {
  trigger,

  /// Kural kapalı ya da eksik.
  inactive,

  /// Bir uyarı ekranı (deneme ya da gerçek) zaten açık.
  screenOpen,

  /// Son tetiklemeden bu yana 30 dakika geçmedi.
  coolingDown,

  /// Pencerede yeterli örnek yok ya da kapsama düşük.
  notEnoughData,

  /// En az bir örnek sınırda ya da altında.
  belowThreshold,
}

/// Aynı kişiye yeniden sorulmadan önce beklenen süre.
const alertCooldown = Duration(minutes: 30);

/// Saf değerlendirme (YT-S2). Pencere `[now - minutes, now]`; pencerede
/// **en az 3 örnek**, **bütün örnekler** sınırın **üstünde** (`>`) ve ilk ile
/// son örnek arası pencerenin en az %80'i ise tetikler. Son tetiklemeden
/// sonra 30 dakika içinde tetiklemez. Saat dilimi farkı anlarla giderilir.
AlertDecision evaluateHeartRateAlert(
  List<HeartRateSample> samples,
  HeartRateAlertRule rule,
  DateTime now, {
  DateTime? lastTriggeredAt,
}) {
  if (!rule.isActive) return AlertDecision.inactive;
  final last = lastTriggeredAt;
  if (last != null && now.difference(last) < alertCooldown) {
    return AlertDecision.coolingDown;
  }
  final window = Duration(minutes: rule.minutes!);
  final start = now.subtract(window);
  final inWindow = [
    for (final s in samples)
      if (!s.at.isBefore(start) && !s.at.isAfter(now)) s,
  ]..sort((a, b) => a.at.compareTo(b.at));
  if (inWindow.length < 3) return AlertDecision.notEnoughData;
  final covered = inWindow.last.at.difference(inWindow.first.at);
  if (covered.inMilliseconds < window.inMilliseconds * 0.8) {
    return AlertDecision.notEnoughData;
  }
  final threshold = rule.thresholdBpm!;
  if (inWindow.any((s) => s.bpm <= threshold)) {
    return AlertDecision.belowThreshold;
  }
  return AlertDecision.trigger;
}

/// Sabit mesaj (YT-S1). Türkçe ek yazılmaz (ad ek almaz). Nabız değeri ve
/// konum **girmez**.
String alertMessage({required int minutes, String? userName}) {
  final who = (userName == null || userName.trim().isEmpty)
      ? 'Yanıbaşı'
      : 'Yanıbaşı, ${userName.trim()}';
  return 'Saatindeki nabız ölçümü $minutes dakikadır belirlediği sınırın '
      'üzerinde. Ulaşmayı dene. ($who)';
}

const alertMedicalNote =
    'Bu bir tıbbi uyarı sistemi değildir. Saat ölçümleri hatalı olabilir; '
    "uyarı gelmemesi her şeyin yolunda olduğu anlamına gelmez. Acil durumda "
    "112'yi ara.";
