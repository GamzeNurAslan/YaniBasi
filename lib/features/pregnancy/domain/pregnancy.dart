import '../../../core/dates/calendar_date.dart';

enum PregnancyStatus { active, completed, ended }

class Pregnancy {
  const Pregnancy({
    required this.id,
    required this.status,
    this.lmpDate,
    this.doctorDueDate,
    this.endedOn,
  });

  final String id;
  final PregnancyStatus status;
  final DateTime? lmpDate; // yalnızca tarih: yerel gece yarısı
  final DateTime? doctorDueDate;
  final DateTime? endedOn;

  factory Pregnancy.fromJson(Map<String, dynamic> json) {
    return Pregnancy(
      id: json['id'] as String,
      // Bilinmeyen değer ArgumentError fırlatır: sessizce varsayılana düşmez.
      status: PregnancyStatus.values.byName(json['status'] as String),
      lmpDate: CalendarDate.tryParse(json['lmp_date'] as String?),
      doctorDueDate: CalendarDate.tryParse(json['doctor_due_date'] as String?),
      endedOn: CalendarDate.tryParse(json['ended_on'] as String?),
    );
  }

  /// Insert/update gövdesi. id, user_id, created_at, updated_at GÖNDERİLMEZ.
  Map<String, dynamic> toWriteJson() => {
    'lmp_date': CalendarDate.formatOrNull(lmpDate),
    'doctor_due_date': CalendarDate.formatOrNull(doctorDueDate),
    'status': status.name,
    'ended_on': CalendarDate.formatOrNull(endedOn),
  };
}
