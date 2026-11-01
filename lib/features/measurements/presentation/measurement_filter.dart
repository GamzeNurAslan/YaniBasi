import '../domain/measurement_series.dart';
import '../domain/measurement_type.dart';

/// Ölçüm listesinin filtresi; `measurementsProvider` family anahtarıdır.
class MeasurementFilter {
  const MeasurementFilter({
    this.type,
    this.range = MeasurementRange.last30Days,
  });

  /// `null`: bütün türler.
  final MeasurementType? type;
  final MeasurementRange range;

  @override
  bool operator ==(Object other) =>
      other is MeasurementFilter && other.type == type && other.range == range;

  @override
  int get hashCode => Object.hash(type, range);
}
