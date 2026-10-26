import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/features/pregnancy/domain/pregnancy.dart';

void main() {
  test('fromJson tarihleri yerel gece yarısı olarak okur', () {
    final p = Pregnancy.fromJson({
      'id': 'p1',
      'status': 'completed',
      'lmp_date': '2026-06-01',
      'doctor_due_date': '2027-03-08',
      'ended_on': '2027-03-01',
    });
    expect(p.id, 'p1');
    expect(p.status, PregnancyStatus.completed);
    expect(p.lmpDate, DateTime(2026, 6, 1));
    expect(p.lmpDate!.isUtc, isFalse);
    expect(p.doctorDueDate, DateTime(2027, 3, 8));
    expect(p.endedOn, DateTime(2027, 3, 1));
  });

  test('fromJson null tarihlerle çalışır', () {
    final p = Pregnancy.fromJson({
      'id': 'p1',
      'status': 'active',
      'lmp_date': null,
      'doctor_due_date': '2027-03-08',
      'ended_on': null,
    });
    expect(p.lmpDate, isNull);
    expect(p.endedOn, isNull);
    expect(p.doctorDueDate, DateTime(2027, 3, 8));
  });

  test('gidiş-dönüş: fromJson(toWriteJson) aynı değerleri verir', () {
    final original = Pregnancy(
      id: 'p1',
      status: PregnancyStatus.ended,
      lmpDate: DateTime(2026, 6, 1),
      endedOn: DateTime(2026, 9, 30),
    );
    final json = original.toWriteJson();
    final back = Pregnancy.fromJson({'id': 'p1', ...json});
    expect(back.status, original.status);
    expect(back.lmpDate, original.lmpDate);
    expect(back.doctorDueDate, isNull);
    expect(back.endedOn, original.endedOn);
  });

  test('toWriteJson tarihleri yyyy-MM-dd yazar; id ve user_id göndermez', () {
    final json = Pregnancy(
      id: 'p1',
      status: PregnancyStatus.active,
      lmpDate: DateTime(2026, 6, 1),
    ).toWriteJson();
    expect(json['lmp_date'], '2026-06-01');
    expect(json['doctor_due_date'], isNull);
    expect(json['status'], 'active');
    expect(json.containsKey('id'), isFalse);
    expect(json.containsKey('user_id'), isFalse);
  });

  test('bilinmeyen status hata verir', () {
    expect(
      () => Pregnancy.fromJson({
        'id': 'p1',
        'status': 'bilinmeyen',
        'lmp_date': null,
        'doctor_due_date': '2027-03-08',
        'ended_on': null,
      }),
      throwsArgumentError,
    );
  });
}
