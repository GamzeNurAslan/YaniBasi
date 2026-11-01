import 'symptom_type.dart';

/// Kayıtlı bir belirti. `fromJson` BT3.5'te eklenir.
class SymptomLog {
  const SymptomLog({
    required this.id,
    required this.symptom,
    required this.severity,
    required this.loggedAt,
    this.note,
  });

  final String id;
  final SymptomType symptom;
  final int severity;
  final DateTime loggedAt;
  final String? note;
}
