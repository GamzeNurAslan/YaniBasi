import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/features/appointments/domain/appointment.dart';

Map<String, dynamic> _row([Map<String, dynamic> values = const {}]) => {
  'id': 'a1',
  'pregnancy_id': 'p1',
  'title': 'Kontrol',
  'scheduled_at': '2026-11-12T11:00:00+00:00',
  'doctor_name': null,
  'location': null,
  'notes': null,
  'status': 'planned',
  'reminder_offset_minutes': null,
  ...values,
};

void main() {
  test('fromJson: tüm alanlar okunur, scheduledAt yerel saattir', () {
    final a = Appointment.fromJson(
      _row({
        'doctor_name': 'Dr. Deneme',
        'location': 'Poliklinik 3',
        'notes': 'aç gel',
        'reminder_offset_minutes': 60,
      }),
    );
    expect(a.id, 'a1');
    expect(a.pregnancyId, 'p1');
    expect(a.title, 'Kontrol');
    expect(a.doctorName, 'Dr. Deneme');
    expect(a.location, 'Poliklinik 3');
    expect(a.notes, 'aç gel');
    expect(a.status, AppointmentStatus.planned);
    expect(a.reminderOffsetMinutes, 60);
    expect(a.scheduledAt.isUtc, isFalse);
    expect(a.scheduledAt, DateTime.utc(2026, 11, 12, 11).toLocal());
  });

  test('fromJson: isteğe bağlı alanlar null olabilir', () {
    final a = Appointment.fromJson(_row());
    expect(a.doctorName, isNull);
    expect(a.location, isNull);
    expect(a.notes, isNull);
    expect(a.reminderOffsetMinutes, isNull);
  });

  test('fromJson: üç durum da okunur', () {
    for (final entry in {
      'planned': AppointmentStatus.planned,
      'completed': AppointmentStatus.completed,
      'cancelled': AppointmentStatus.cancelled,
    }.entries) {
      expect(
        Appointment.fromJson(_row({'status': entry.key})).status,
        entry.value,
      );
    }
  });

  test('fromJson: bilinmeyen status hata verir', () {
    expect(
      () => Appointment.fromJson(_row({'status': 'rescheduled'})),
      throwsArgumentError,
    );
  });

  test('toWriteJson: sunucu alanları gönderilmez, zaman UTC yazılır', () {
    final input = AppointmentInput(
      pregnancyId: 'p1',
      title: 'Kontrol',
      scheduledAt: DateTime(2026, 11, 12, 14),
      doctorName: 'Dr. Deneme',
      reminderOffsetMinutes: 30,
    );
    final json = input.toWriteJson();
    expect(json.keys, isNot(contains('id')));
    expect(json.keys, isNot(contains('user_id')));
    expect(json.keys, isNot(contains('created_at')));
    expect(json.keys, isNot(contains('updated_at')));
    expect(json['pregnancy_id'], 'p1');
    expect(json['status'], 'planned');
    expect(json['doctor_name'], 'Dr. Deneme');
    expect(json['location'], isNull);
    expect(json['reminder_offset_minutes'], 30);
    expect(DateTime.parse(json['scheduled_at'] as String).isUtc, isTrue);
  });

  test('saat dilimi: 14:00 yerel kaydedilen randevu modelde 14:00', () {
    final local = DateTime(2026, 11, 12, 14);
    final json = AppointmentInput(
      pregnancyId: 'p1',
      title: 'Kontrol',
      scheduledAt: local,
    ).toWriteJson();
    final a = Appointment.fromJson(
      _row({'scheduled_at': json['scheduled_at']}),
    );
    expect(a.scheduledAt, local);
    expect(a.scheduledAt.hour, 14);
  });

  test('toWriteJson: durum verilirse yazılır', () {
    final json = AppointmentInput(
      pregnancyId: 'p1',
      title: 'Kontrol',
      scheduledAt: DateTime(2026, 11, 12, 14),
      status: AppointmentStatus.cancelled,
    ).toWriteJson();
    expect(json['status'], 'cancelled');
  });
}
