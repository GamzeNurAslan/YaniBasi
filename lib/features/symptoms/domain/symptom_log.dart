import 'symptom_type.dart';

/// Kayıtlı bir belirti.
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

  factory SymptomLog.fromJson(Map<String, dynamic> json) {
    return SymptomLog(
      id: json['id'] as String,
      // Bilinmeyen değer ArgumentError fırlatır: sessizce varsayılana düşmez.
      symptom: SymptomType.fromDb(json['symptom'] as String),
      severity: (json['severity'] as num).toInt(),
      loggedAt: DateTime.parse(json['logged_at'] as String).toLocal(),
      note: json['note'] as String?,
    );
  }
}
