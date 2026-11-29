import 'package:intl/intl.dart';

/// Takip listelerinin gün başlığı (PNG 13, 15): "Bugün", "Dün · 28 Kasım",
/// sonra "26 Kasım Perşembe". [now] yoksa her zaman tarih.
String trackingDayLabel(DateTime day, DateTime? now) {
  final d = DateTime(day.year, day.month, day.day);
  if (now != null) {
    final today = DateTime(now.year, now.month, now.day);
    if (d == today) return 'Bugün';
    if (d == DateTime(today.year, today.month, today.day - 1)) {
      return 'Dün · ${DateFormat('d MMMM', 'tr_TR').format(d)}';
    }
  }
  return DateFormat('d MMMM EEEE', 'tr_TR').format(d);
}

/// Sıralı listeyi (en yeni önce) takvim gününe göre gruplar; sıra korunur.
List<(DateTime, List<T>)> groupByDay<T>(
  List<T> items,
  DateTime Function(T) at,
) {
  final result = <(DateTime, List<T>)>[];
  for (final item in items) {
    final t = at(item);
    final day = DateTime(t.year, t.month, t.day);
    if (result.isNotEmpty && result.last.$1 == day) {
      result.last.$2.add(item);
    } else {
      result.add((day, [item]));
    }
  }
  return result;
}
