import 'dart:convert';

/// Saat:dakika (gün içi). Flutter'a bağlı olmayan `TimeOfDay` karşılığı.
class ClockTime implements Comparable<ClockTime> {
  const ClockTime(this.hour, this.minute);

  final int hour;
  final int minute;

  int get minutes => hour * 60 + minute;

  /// "09:00".
  String get label =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

  static ClockTime? tryParse(Object? raw) {
    if (raw is! String) return null;
    final parts = raw.split(':');
    if (parts.length != 2) return null;
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    if (h == null || m == null || h < 0 || h > 23 || m < 0 || m > 59) {
      return null;
    }
    return ClockTime(h, m);
  }

  @override
  int compareTo(ClockTime other) => minutes.compareTo(other.minutes);

  @override
  bool operator ==(Object other) =>
      other is ClockTime && other.hour == hour && other.minute == minute;

  @override
  int get hashCode => Object.hash(hour, minute);

  @override
  String toString() => label;
}

/// Su ve vitamin hatırlatıcı ayarları (YT10). Yalnızca bu telefonda tutulur.
/// Eski ya da bozuk JSON güvenle varsayılana düşer.
class DailyReminderSettings {
  const DailyReminderSettings({
    this.waterOn = false,
    this.waterStart = const ClockTime(9, 0),
    this.waterEnd = const ClockTime(21, 0),
    this.waterIntervalHours = 2,
    this.vitaminOn = false,
    this.vitaminAt = const ClockTime(9, 0),
    this.quietStart = const ClockTime(22, 0),
    this.quietEnd = const ClockTime(8, 0),
  });

  static const intervals = [1, 2, 3];

  final bool waterOn;
  final ClockTime waterStart;
  final ClockTime waterEnd;
  final int waterIntervalHours;
  final bool vitaminOn;
  final ClockTime vitaminAt;
  final ClockTime quietStart;
  final ClockTime quietEnd;

  DailyReminderSettings copyWith({
    bool? waterOn,
    ClockTime? waterStart,
    ClockTime? waterEnd,
    int? waterIntervalHours,
    bool? vitaminOn,
    ClockTime? vitaminAt,
    ClockTime? quietStart,
    ClockTime? quietEnd,
  }) => DailyReminderSettings(
    waterOn: waterOn ?? this.waterOn,
    waterStart: waterStart ?? this.waterStart,
    waterEnd: waterEnd ?? this.waterEnd,
    waterIntervalHours: waterIntervalHours ?? this.waterIntervalHours,
    vitaminOn: vitaminOn ?? this.vitaminOn,
    vitaminAt: vitaminAt ?? this.vitaminAt,
    quietStart: quietStart ?? this.quietStart,
    quietEnd: quietEnd ?? this.quietEnd,
  );

  String toJsonString() => jsonEncode({
    'waterOn': waterOn,
    'waterStart': waterStart.label,
    'waterEnd': waterEnd.label,
    'waterInterval': waterIntervalHours,
    'vitaminOn': vitaminOn,
    'vitaminAt': vitaminAt.label,
    'quietStart': quietStart.label,
    'quietEnd': quietEnd.label,
  });

  static DailyReminderSettings fromJsonString(String? raw) {
    const d = DailyReminderSettings();
    if (raw == null || raw.isEmpty) return d;
    try {
      final map = jsonDecode(raw);
      if (map is! Map) return d;
      final interval = map['waterInterval'];
      return DailyReminderSettings(
        waterOn: map['waterOn'] == true,
        waterStart: ClockTime.tryParse(map['waterStart']) ?? d.waterStart,
        waterEnd: ClockTime.tryParse(map['waterEnd']) ?? d.waterEnd,
        waterIntervalHours: interval is int && intervals.contains(interval)
            ? interval
            : d.waterIntervalHours,
        vitaminOn: map['vitaminOn'] == true,
        vitaminAt: ClockTime.tryParse(map['vitaminAt']) ?? d.vitaminAt,
        quietStart: ClockTime.tryParse(map['quietStart']) ?? d.quietStart,
        quietEnd: ClockTime.tryParse(map['quietEnd']) ?? d.quietEnd,
      );
    } on FormatException {
      return d;
    }
  }
}

/// [t] sessiz saatlerin içinde mi? Başlangıç dahil, bitiş hariç. Gece yarısını
/// geçen aralık (22:00–08:00) desteklenir; başlangıç = bitiş ise sessiz saat yok.
bool isQuietTime(ClockTime t, ClockTime start, ClockTime end) {
  if (start == end) return false;
  if (start.minutes < end.minutes) {
    return t.minutes >= start.minutes && t.minutes < end.minutes;
  }
  return t.minutes >= start.minutes || t.minutes < end.minutes;
}

/// Su hatırlatma saatleri: başlangıçtan bitişe (dahil) aralık adımlarıyla;
/// sessiz saatlerdeki zamanlar çıkarılır. Kapalıysa boş. En çok 24 saat.
List<ClockTime> waterReminderTimes(DailyReminderSettings s) {
  if (!s.waterOn) return const [];
  final step = s.waterIntervalHours * 60;
  final times = <ClockTime>[];
  for (
    var m = s.waterStart.minutes;
    m <= s.waterEnd.minutes && times.length < 24;
    m += step
  ) {
    final t = ClockTime(m ~/ 60, m % 60);
    if (!isQuietTime(t, s.quietStart, s.quietEnd)) times.add(t);
  }
  return times;
}

/// Vitamin hatırlatma saati; kapalıysa ya da sessiz saatteyse `null`.
ClockTime? vitaminReminderTime(DailyReminderSettings s) {
  if (!s.vitaminOn) return null;
  if (isQuietTime(s.vitaminAt, s.quietStart, s.quietEnd)) return null;
  return s.vitaminAt;
}

/// [now]'dan sonraki ilk su hatırlatması (bugün ya da yarın ilk saat).
ClockTime? nextWaterReminder(DailyReminderSettings s, DateTime now) {
  final times = waterReminderTimes(s);
  if (times.isEmpty) return null;
  final current = now.hour * 60 + now.minute;
  for (final t in times) {
    if (t.minutes > current) return t;
  }
  return times.first;
}

/// Vitamin "alındı" günleri (`yyyy-MM-dd`). Yalnızca bu telefonda; en çok 60
/// gün tutulur.
class VitaminLog {
  const VitaminLog([this.dates = const {}]);

  final Set<String> dates;

  bool takenOn(String day) => dates.contains(day);

  VitaminLog toggle(String day) {
    final next = {...dates};
    if (!next.remove(day)) next.add(day);
    final sorted = next.toList()..sort();
    return VitaminLog(
      sorted.length > 60 ? sorted.sublist(sorted.length - 60).toSet() : next,
    );
  }

  /// [today]'e kadar son 7 gün (eskiden yeniye): (gün, alındı mı).
  List<({DateTime day, bool taken})> last7(DateTime today) => [
    for (var i = 6; i >= 0; i--)
      () {
        final d = DateTime(today.year, today.month, today.day - i);
        return (day: d, taken: dates.contains(dayKey(d)));
      }(),
  ];

  static String dayKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  String toJsonString() => jsonEncode((dates.toList()..sort()));

  static VitaminLog fromJsonString(String? raw) {
    if (raw == null || raw.isEmpty) return const VitaminLog();
    try {
      final list = jsonDecode(raw);
      if (list is! List) return const VitaminLog();
      final re = RegExp(r'^\d{4}-\d{2}-\d{2}$');
      return VitaminLog({
        for (final e in list)
          if (e is String && re.hasMatch(e)) e,
      });
    } on FormatException {
      return const VitaminLog();
    }
  }
}
