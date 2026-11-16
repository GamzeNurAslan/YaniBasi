import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/features/appointments/domain/appointment.dart';
import 'package:yanibasi_app/features/appointments/domain/appointment_question.dart';
import 'package:yanibasi_app/features/measurements/domain/measurement.dart';
import 'package:yanibasi_app/features/measurements/domain/measurement_type.dart';
import 'package:yanibasi_app/features/report/domain/report_data.dart';

void main() {
  final allTypes = MeasurementType.values.toSet();

  ReportOptions makeOptions({
    DateTime? from,
    DateTime? to,
    Set<MeasurementType>? types,
    bool includeAppointments = true,
    bool includeQuestions = true,
  }) {
    return ReportOptions(
      from: from ?? DateTime(2026, 1, 1),
      to: to ?? DateTime(2026, 12, 31),
      types: types ?? allTypes,
      includeAppointments: includeAppointments,
      includeQuestions: includeQuestions,
    );
  }

  Measurement makeMeasurement({
    required String id,
    required MeasurementType type,
    required DateTime measuredAt,
  }) {
    return Measurement(
      id: id,
      pregnancyId: 'pregnancy-1',
      type: type,
      measuredAt: measuredAt,
    );
  }

  Appointment makeAppointment({
    required String id,
    required DateTime scheduledAt,
    AppointmentStatus status = AppointmentStatus.planned,
  }) {
    return Appointment(
      id: id,
      pregnancyId: 'pregnancy-1',
      title: id,
      scheduledAt: scheduledAt,
      status: status,
    );
  }

  test('boş rapor isEmpty true döner', () {
    final result = buildReportData(
      options: makeOptions(),
      now: DateTime(2026, 11, 16),
      measurements: const [],
      appointments: const [],
      questionsByAppointment: const {},
    );

    expect(result.isEmpty, isTrue);
    expect(result.measurements, isEmpty);
    expect(result.appointments, isEmpty);
  });

  test('ölçümleri tür ve tarih aralığına göre filtreler', () {
    final result = buildReportData(
      options: makeOptions(
        from: DateTime(2026, 5, 1),
        to: DateTime(2026, 5, 31),
        types: {MeasurementType.weight},
      ),
      now: DateTime(2026, 11, 16),
      measurements: [
        makeMeasurement(
          id: 'before',
          type: MeasurementType.weight,
          measuredAt: DateTime(2026, 4, 30),
        ),
        makeMeasurement(
          id: 'from',
          type: MeasurementType.weight,
          measuredAt: DateTime(2026, 5, 1),
        ),
        makeMeasurement(
          id: 'wrong-type',
          type: MeasurementType.pulse,
          measuredAt: DateTime(2026, 5, 10),
        ),
        makeMeasurement(
          id: 'to',
          type: MeasurementType.weight,
          measuredAt: DateTime(2026, 5, 31),
        ),
        makeMeasurement(
          id: 'after',
          type: MeasurementType.weight,
          measuredAt: DateTime(2026, 6, 1),
        ),
      ],
      appointments: const [],
      questionsByAppointment: const {},
    );

    expect(result.measurements.map((item) => item.id).toList(), ['from', 'to']);
  });

  test('ölçümler measuredAt artan sırada gelir', () {
    final result = buildReportData(
      options: makeOptions(),
      now: DateTime(2026, 11, 16),
      measurements: [
        makeMeasurement(
          id: 'late',
          type: MeasurementType.weight,
          measuredAt: DateTime(2026, 6, 10),
        ),
        makeMeasurement(
          id: 'early',
          type: MeasurementType.weight,
          measuredAt: DateTime(2026, 5, 10),
        ),
      ],
      appointments: const [],
      questionsByAppointment: const {},
    );

    expect(result.measurements.map((item) => item.id).toList(), [
      'early',
      'late',
    ]);
  });

  test('iptal edilmiş randevular rapora alınmaz', () {
    final result = buildReportData(
      options: makeOptions(),
      now: DateTime(2026, 11, 16),
      measurements: const [],
      appointments: [
        makeAppointment(id: 'planned', scheduledAt: DateTime(2026, 5, 2)),
        makeAppointment(
          id: 'cancelled',
          scheduledAt: DateTime(2026, 5, 1),
          status: AppointmentStatus.cancelled,
        ),
      ],
      questionsByAppointment: const {},
    );

    expect(result.appointments, hasLength(1));
    expect(result.appointments.single.appointment.id, 'planned');
  });

  test('randevular scheduledAt artan sırada gelir', () {
    final result = buildReportData(
      options: makeOptions(),
      now: DateTime(2026, 11, 16),
      measurements: const [],
      appointments: [
        makeAppointment(id: 'late', scheduledAt: DateTime(2026, 6, 10)),
        makeAppointment(id: 'early', scheduledAt: DateTime(2026, 5, 10)),
      ],
      questionsByAppointment: const {},
    );

    expect(result.appointments.map((item) => item.appointment.id).toList(), [
      'early',
      'late',
    ]);
  });

  test('includeQuestions false ise sorular boş gelir', () {
    final result = buildReportData(
      options: makeOptions(includeQuestions: false),
      now: DateTime(2026, 11, 16),
      measurements: const [],
      appointments: [
        makeAppointment(
          id: 'appointment-1',
          scheduledAt: DateTime(2026, 5, 10),
        ),
      ],
      questionsByAppointment: {
        'appointment-1': [
          AppointmentQuestion(
            id: 'question-1',
            appointmentId: 'appointment-1',
            question: 'Doktora sorulacak soru',
            isAsked: true,
            position: 0,
            answerNote: 'Yanıt notu',
          ),
        ],
      },
    );

    expect(result.appointments.single.questions, isEmpty);
  });

  test('includeQuestions true ise answerNote korunur', () {
    final result = buildReportData(
      options: makeOptions(includeQuestions: true),
      now: DateTime(2026, 11, 16),
      measurements: const [],
      appointments: [
        makeAppointment(
          id: 'appointment-1',
          scheduledAt: DateTime(2026, 5, 10),
        ),
      ],
      questionsByAppointment: {
        'appointment-1': [
          AppointmentQuestion(
            id: 'question-1',
            appointmentId: 'appointment-1',
            question: 'Doktora sorulacak soru',
            isAsked: true,
            position: 0,
            answerNote: 'Yanıt notu',
          ),
        ],
      },
    );

    expect(
      result.appointments.single.questions.single.answerNote,
      'Yanıt notu',
    );
  });
}
