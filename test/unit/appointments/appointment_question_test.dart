import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/features/appointments/domain/appointment_question.dart';

void main() {
  test('fromJson: tüm kolonlar okunur', () {
    final q = AppointmentQuestion.fromJson({
      'id': 'q1',
      'appointment_id': 'a1',
      'question': 'Hangi vitaminleri almalıyım?',
      'answer_note': 'Doktor yazdı',
      'is_asked': true,
      'position': 2,
    });
    expect(q.id, 'q1');
    expect(q.appointmentId, 'a1');
    expect(q.question, 'Hangi vitaminleri almalıyım?');
    expect(q.answerNote, 'Doktor yazdı');
    expect(q.isAsked, isTrue);
    expect(q.position, 2);
  });

  test('fromJson: answer_note null olabilir', () {
    final q = AppointmentQuestion.fromJson({
      'id': 'q1',
      'appointment_id': 'a1',
      'question': 'Soru',
      'answer_note': null,
      'is_asked': false,
      'position': 0,
    });
    expect(q.answerNote, isNull);
    expect(q.isAsked, isFalse);
  });
}
