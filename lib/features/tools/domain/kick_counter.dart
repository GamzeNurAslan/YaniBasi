import 'dart:convert';

/// Bebek tekmesi sayacının değişmez durumu. Yalnızca bu oturumda tutulur.
class KickCounterState {
  const KickCounterState({this.count = 0, this.startedAt});

  final int count;

  /// İlk tekmenin kaydedildiği an; sayaç sıfırken `null`.
  final DateTime? startedAt;

  KickCounterState add(DateTime now) =>
      KickCounterState(count: count + 1, startedAt: startedAt ?? now);

  /// Son tekmeyi geri alır; sayaç 0'a inerse başlangıç da silinir.
  KickCounterState undo() {
    if (count <= 1) return const KickCounterState();
    return KickCounterState(count: count - 1, startedAt: startedAt);
  }

  KickCounterState reset() => const KickCounterState();

  String toJsonString() =>
      jsonEncode({'count': count, 'startedAt': startedAt?.toIso8601String()});

  /// Saklanan sayı yalnızca başladığı gün geçerlidir; ertesi gün sıfırdır.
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
      final sameDay =
          started.year == now.year &&
          started.month == now.month &&
          started.day == now.day;
      if (!sameDay) return const KickCounterState();
      return KickCounterState(count: count.clamp(0, 9999), startedAt: started);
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
