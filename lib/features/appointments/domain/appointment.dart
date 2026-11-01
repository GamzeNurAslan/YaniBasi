enum AppointmentStatus { planned, completed, cancelled }

/// Kaydedilmiş bir randevu.
class Appointment {
  const Appointment({
    required this.id,
    required this.pregnancyId,
    required this.title,
    required this.scheduledAt,
    required this.status,
    this.doctorName,
    this.location,
    this.notes,
    this.reminderOffsetMinutes,
  });

  final String id;
  final String pregnancyId;
  final String title;
  final DateTime scheduledAt; // yerel saat
  final String? doctorName;
  final String? location;
  final String? notes;
  final AppointmentStatus status;
  final int? reminderOffsetMinutes;

  factory Appointment.fromJson(Map<String, dynamic> json) {
    return Appointment(
      id: json['id'] as String,
      pregnancyId: json['pregnancy_id'] as String,
      title: json['title'] as String,
      scheduledAt: DateTime.parse(json['scheduled_at'] as String).toLocal(),
      doctorName: json['doctor_name'] as String?,
      location: json['location'] as String?,
      notes: json['notes'] as String?,
      // Bilinmeyen değer ArgumentError fırlatır: sessizce varsayılana düşmez.
      status: AppointmentStatus.values.byName(json['status'] as String),
      reminderOffsetMinutes: json['reminder_offset_minutes'] as int?,
    );
  }
}

/// Randevu yazma girdisi (ekleme ve güncelleme).
class AppointmentInput {
  const AppointmentInput({
    required this.pregnancyId,
    required this.title,
    required this.scheduledAt,
    this.doctorName,
    this.location,
    this.notes,
    this.status = AppointmentStatus.planned,
    this.reminderOffsetMinutes,
  });

  final String pregnancyId;
  final String title;
  final DateTime scheduledAt; // yerel saat
  final String? doctorName;
  final String? location;
  final String? notes;
  final AppointmentStatus status;
  final int? reminderOffsetMinutes;

  /// Insert/update gövdesi. id, user_id, created_at, updated_at GÖNDERİLMEZ.
  Map<String, dynamic> toWriteJson() => {
    'pregnancy_id': pregnancyId,
    'title': title,
    'scheduled_at': scheduledAt.toUtc().toIso8601String(),
    'doctor_name': doctorName,
    'location': location,
    'notes': notes,
    'status': status.name,
    'reminder_offset_minutes': reminderOffsetMinutes,
  };
}
