/// Bir randevu için doktora sorulacak soru.
class AppointmentQuestion {
  const AppointmentQuestion({
    required this.id,
    required this.appointmentId,
    required this.question,
    required this.isAsked,
    required this.position,
    this.answerNote,
  });

  final String id;
  final String appointmentId;
  final String question;
  final String? answerNote;
  final bool isAsked;
  final int position;

  factory AppointmentQuestion.fromJson(Map<String, dynamic> json) {
    return AppointmentQuestion(
      id: json['id'] as String,
      appointmentId: json['appointment_id'] as String,
      question: json['question'] as String,
      answerNote: json['answer_note'] as String?,
      isAsked: json['is_asked'] as bool,
      position: json['position'] as int,
    );
  }
}
