import 'symptom_type.dart';

/// Belirti formunun gönderdiği girdi. BT3.5 repository'si bunu JSON'a çevirir.
class SymptomInput {
  const SymptomInput({
    required this.symptom,
    required this.severity,
    required this.loggedAt,
    this.note,
  });

  final SymptomType symptom;

  /// 1 (çok hafif) – 5 (çok şiddetli); tıbbi derece değildir.
  final int severity;
  final DateTime loggedAt;
  final String? note;
}
