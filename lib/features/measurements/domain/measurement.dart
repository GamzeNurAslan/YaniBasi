import 'measurement_type.dart';

/// Kaydedilmiş bir sağlık ölçümü. Yalnızca ölçüm türüne ait değerler doludur.
class Measurement {
  const Measurement({
    required this.id,
    required this.pregnancyId,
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

  final String id;
  final String pregnancyId;
  final MeasurementType type;
  final DateTime measuredAt; // yerel saat
  final double? weightKg;
  final int? systolicMmhg;
  final int? diastolicMmhg;
  final int? pulseBpm;
  final int? glucoseMgDl;
  final GlucoseContext? glucoseContext;
  final String? note;

  factory Measurement.fromJson(Map<String, dynamic> json) {
    final context = json['glucose_context'] as String?;
    return Measurement(
      id: json['id'] as String,
      pregnancyId: json['pregnancy_id'] as String,
      // Bilinmeyen değer ArgumentError fırlatır: sessizce varsayılana düşmez.
      type: MeasurementType.fromDb(json['type'] as String),
      measuredAt: DateTime.parse(json['measured_at'] as String).toLocal(),
      // numeric(5,2) JSON'da 72 veya 72.5 gelebilir.
      weightKg: (json['weight_kg'] as num?)?.toDouble(),
      systolicMmhg: json['systolic_mmhg'] as int?,
      diastolicMmhg: json['diastolic_mmhg'] as int?,
      pulseBpm: json['pulse_bpm'] as int?,
      glucoseMgDl: json['glucose_mg_dl'] as int?,
      glucoseContext: context == null ? null : GlucoseContext.fromDb(context),
      note: json['note'] as String?,
    );
  }
}
