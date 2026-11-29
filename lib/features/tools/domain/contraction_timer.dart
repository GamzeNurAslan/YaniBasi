import 'dart:convert';

/// Tek bir kasılma: başlangıç anı ve süresi.
class Contraction {
  const Contraction({required this.start, required this.duration});

  final DateTime start;
  final Duration duration;
}

/// Kasılma zamanlayıcısının değişmez durumu. Yalnızca bu oturumda tutulur;
/// hiçbir yere kaydedilmez ve yorumlanmaz.
class ContractionTimerState {
  const ContractionTimerState({this.records = const [], this.activeStart});

  /// Biten kasılmalar, eskiden yeniye.
  final List<Contraction> records;

  /// Şu an süren kasılmanın başlangıcı; yoksa `null`.
  final DateTime? activeStart;

  bool get isRunning => activeStart != null;

  ContractionTimerState start(DateTime now) {
    if (isRunning) return this;
    return ContractionTimerState(records: records, activeStart: now);
  }

  ContractionTimerState stop(DateTime now) {
    final begin = activeStart;
    if (begin == null) return this;
    final length = now.difference(begin);
    return ContractionTimerState(
      records: [
        ...records,
        Contraction(
          start: begin,
          duration: length.isNegative ? Duration.zero : length,
        ),
      ],
    );
  }

  ContractionTimerState reset() => const ContractionTimerState();

  /// Yalnızca biten kasılmalar saklanır; süren kasılma saklanmaz.
  String toJsonString() => jsonEncode([
    for (final r in records)
      {'start': r.start.toIso8601String(), 'seconds': r.duration.inSeconds},
  ]);

  static ContractionTimerState fromJsonString(String? raw) {
    if (raw == null) return const ContractionTimerState();
    try {
      final list = jsonDecode(raw);
      if (list is! List) return const ContractionTimerState();
      final records = <Contraction>[];
      for (final e in list) {
        if (e is! Map) continue;
        final start = DateTime.tryParse('${e['start']}');
        final seconds = e['seconds'];
        if (start != null && seconds is int && seconds >= 0) {
          records.add(
            Contraction(
              start: start,
              duration: Duration(seconds: seconds),
            ),
          );
        }
      }
      records.sort((a, b) => a.start.compareTo(b.start));
      return ContractionTimerState(records: records);
    } on FormatException {
      return const ContractionTimerState();
    }
  }

  /// [index]. kasılmanın başlangıcı ile bir öncekinin başlangıcı arasındaki
  /// süre. İlk kasılmada `null`.
  Duration? intervalBefore(int index) {
    if (index <= 0 || index >= records.length) return null;
    return records[index].start.difference(records[index - 1].start);
  }

  /// Biten kasılmaların ortalama süresi; kayıt yoksa `null`.
  Duration? get averageDuration {
    if (records.isEmpty) return null;
    final total = records.fold<int>(0, (sum, r) => sum + r.duration.inSeconds);
    return Duration(seconds: (total / records.length).round());
  }

  /// Kasılmalar arasındaki ortalama süre (başlangıçtan başlangıca); en az iki
  /// kayıt gerekir.
  Duration? get averageInterval {
    if (records.length < 2) return null;
    final total = records.last.start.difference(records.first.start);
    return Duration(seconds: (total.inSeconds / (records.length - 1)).round());
  }
}

/// "3:05" ya da "12 sn" gibi kısa süre metni.
String formatShortDuration(Duration d) {
  final seconds = d.inSeconds;
  if (seconds < 60) return '$seconds sn';
  final m = seconds ~/ 60;
  final s = (seconds % 60).toString().padLeft(2, '0');
  return '$m:$s';
}
