import 'dart:convert';

/// Bebek tekmesi sayacının değişmez durumu. Yalnızca bu telefonda tutulur.
///
/// YT6.1 (onay: Büşra Tıraş, 2026-11-29): zaman şeridi için tekme saatleri
/// [kicks] da tutulur. Eski kayıtta (saatsiz) [kicks] boş başlar; sayı ve
/// başlangıç korunur.
class KickCounterState {
  const KickCounterState({
    this.count = 0,
    this.startedAt,
    this.kicks = const [],
  });

  final int count;

  /// İlk tekmenin kaydedildiği an; sayaç sıfırken `null`.
  final DateTime? startedAt;

  /// Tekme anları, eskiden yeniye. Eski kayıtta saati bilinmeyen tekmeler
  /// listede yoktur (`kicks.length <= count`). En çok [maxKicks] tutulur.
  final List<DateTime> kicks;

  static const maxKicks = 200;

  KickCounterState add(DateTime now) {
    final next = [...kicks, now];
    return KickCounterState(
      count: count + 1,
      startedAt: startedAt ?? now,
      kicks: next.length > maxKicks
          ? next.sublist(next.length - maxKicks)
          : next,
    );
  }

  /// Son tekmeyi geri alır; sayaç 0'a inerse başlangıç da silinir.
  KickCounterState undo() {
    if (count <= 1) return const KickCounterState();
    // Saati bilinen tekme sayısı sayıdan azsa (eski kayıt), geri alınan
    // tekme saatsiz olanlardandır: liste değişmez.
    final dropLast = kicks.isNotEmpty && kicks.length >= count;
    return KickCounterState(
      count: count - 1,
      startedAt: startedAt,
      kicks: dropLast ? kicks.sublist(0, kicks.length - 1) : kicks,
    );
  }

  KickCounterState reset() => const KickCounterState();

  String toJsonString() => jsonEncode({
    'count': count,
    'startedAt': startedAt?.toIso8601String(),
    'kicks': [for (final k in kicks) k.toIso8601String()],
  });

  /// Saklanan sayı yalnızca başladığı gün geçerlidir; ertesi gün sıfırdır.
  /// `kicks` yoksa ya da bozuksa boş liste (eski kayıt sorunsuz açılır).
  static KickCounterState fromJsonString(String? raw, {required DateTime now}) {
    if (raw == null) return const KickCounterState();
    try {
      final map = jsonDecode(raw);
      if (map is! Map) return const KickCounterState();
      final count = map['count'];
      final started = DateTime.tryParse('${map['startedAt']}');
      if (count is! int || count <= 0 || started == null) {
        return const KickCounterState();
      }
      bool sameDay(DateTime d) =>
          d.year == now.year && d.month == now.month && d.day == now.day;
      if (!sameDay(started)) return const KickCounterState();
      final safeCount = count.clamp(0, 9999);
      final rawKicks = map['kicks'];
      final kicks = <DateTime>[
        if (rawKicks is List)
          for (final k in rawKicks)
            if (k is String)
              if (DateTime.tryParse(k) case final d? when sameDay(d)) d,
      ]..sort();
      final limited = kicks.length > safeCount
          ? kicks.sublist(kicks.length - safeCount)
          : kicks;
      return KickCounterState(
        count: safeCount,
        startedAt: started,
        kicks: limited.length > maxKicks
            ? limited.sublist(limited.length - maxKicks)
            : limited,
      );
    } on FormatException {
      return const KickCounterState();
    }
  }

  /// İlk tekmeden bu yana geçen süre; sayaç sıfırsa `null`.
  Duration? elapsed(DateTime now) {
    final begin = startedAt;
    if (begin == null) return null;
    final d = now.difference(begin);
    return d.isNegative ? Duration.zero : d;
  }
}

/// "05:07" biçiminde dakika:saniye.
String formatClock(Duration d) {
  final m = (d.inSeconds ~/ 60).toString().padLeft(2, '0');
  final s = (d.inSeconds % 60).toString().padLeft(2, '0');
  return '$m:$s';
}
