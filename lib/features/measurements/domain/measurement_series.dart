import 'package:yanibasi_app/core/dates/calendar_date.dart';

import 'measurement.dart';
import 'measurement_type.dart';

/// Ölçümlerin gösterileceği tarih aralığı.
enum MeasurementRange {
  last7Days,
  last30Days,
  sincePregnancyStart;

  /// Kullanıcıya gösterilen Türkçe aralık adı.
  String get label => switch (this) {
    MeasurementRange.last7Days => 'Son 7 gün',
    MeasurementRange.last30Days => 'Son 30 gün',
    MeasurementRange.sincePregnancyStart => 'Gebelik başından beri',
  };
}

/// Seçilen aralığın başlangıç ve bitiş anını hesaplar.
({DateTime from, DateTime to}) rangeBounds(
  MeasurementRange range, {
  required DateTime now,
  required DateTime pregnancyStart,
}) {
  final today = CalendarDate.dateOnly(now);

  final from = switch (range) {
    MeasurementRange.last7Days => CalendarDate.addDays(today, -6),
    MeasurementRange.last30Days => CalendarDate.addDays(today, -29),
    MeasurementRange.sincePregnancyStart => CalendarDate.dateOnly(
      pregnancyStart,
    ),
  };

  return (from: from, to: now);
}

/// Ölçümleri tarih sınırları dahil olacak şekilde filtreler.
List<Measurement> filterByRange(
  List<Measurement> items,
  ({DateTime from, DateTime to}) bounds,
) {
  return items
      .where(
        (item) =>
            !item.measuredAt.isBefore(bounds.from) &&
            !item.measuredAt.isAfter(bounds.to),
      )
      .toList();
}

/// Kilo grafiğinde kullanılacak tek nokta.
class WeightPoint {
  const WeightPoint(this.at, this.kg);

  final DateTime at;
  final double kg;
}

/// Yalnızca kilo ölçümlerini eskiden yeniye sıralı grafik noktalarına dönüştürür.
List<WeightPoint> weightSeries(List<Measurement> items) {
  final points =
      items
          .where(
            (item) =>
                item.type == MeasurementType.weight && item.weightKg != null,
          )
          .map((item) => WeightPoint(item.measuredAt, item.weightKg!))
          .toList()
        ..sort((a, b) => a.at.compareTo(b.at));

  return points;
}
