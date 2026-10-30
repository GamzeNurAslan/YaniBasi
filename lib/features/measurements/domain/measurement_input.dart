import 'measurement_type.dart';

/// Ölçüm formunun gönderdiği girdi. BT3.2 repository'si bunu JSON'a çevirir.
class MeasurementInput {
  const MeasurementInput({
    required this.type,
    required this.measuredAt,
    this.weightKg,
    this.systolicMmhg,
    this.diastolicMmhg,
    this.pulseBpm,
    this.glucoseMgDl,
    this.glucoseContext,
    this.note,
  });

  final MeasurementType type;
  final DateTime measuredAt;
  final double? weightKg;
  final int? systolicMmhg;
  final int? diastolicMmhg;
  final int? pulseBpm;
  final int? glucoseMgDl;
  final GlucoseContext? glucoseContext;
  final String? note;
}
