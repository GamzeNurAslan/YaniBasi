import 'package:yanibasi_app/features/appointments/domain/appointment.dart';
import 'package:yanibasi_app/features/appointments/domain/appointment_question.dart';
import 'package:yanibasi_app/features/measurements/domain/measurement.dart';
import 'package:yanibasi_app/features/measurements/domain/measurement_type.dart';
import 'package:yanibasi_app/features/pregnancy/domain/gestational_age.dart';

class ReportOptions {
  ReportOptions({
    required this.from,
    required this.to,
    required Set<MeasurementType> types,
    required this.includeAppointments,
    required this.includeQuestions,
  }) : types = Set.unmodifiable(types);

  final DateTime from;
  final DateTime to;
  final Set<MeasurementType> types;
  final bool includeAppointments;
  final bool includeQuestions;

  @override
  bool operator ==(Object other) {
    return other is ReportOptions &&
        other.from == from &&
        other.to == to &&
        other.includeAppointments == includeAppointments &&
        other.includeQuestions == includeQuestions &&
        other.types.length == types.length &&
        other.types.containsAll(types);
  }

  @override
  int get hashCode => Object.hash(
    from,
    to,
    Object.hashAllUnordered(types),
    includeAppointments,
    includeQuestions,
  );
}

class ReportData {
  const ReportData({
    required this.displayName,
    required this.pregnancy,
    required this.generatedAt,
    required this.measurements,
    required this.appointments,
    required this.options,
  });

  final String? displayName;
  final GestationalAge? pregnancy;
  final DateTime generatedAt;
  final List<Measurement> measurements;
  final List<({Appointment appointment, List<AppointmentQuestion> questions})>
  appointments;
  final ReportOptions options;

  bool get isEmpty => measurements.isEmpty && appointments.isEmpty;
}

ReportData buildReportData({
  required ReportOptions options,
  required DateTime now,
  String? displayName,
  GestationalAge? pregnancy,
  required List<Measurement> measurements,
  required List<Appointment> appointments,
  required Map<String, List<AppointmentQuestion>> questionsByAppointment,
}) {
  final filteredMeasurements =
      measurements
          .where(
            (measurement) =>
                options.types.contains(measurement.type) &&
                _inRange(measurement.measuredAt, options.from, options.to),
          )
          .toList()
        ..sort((a, b) => a.measuredAt.compareTo(b.measuredAt));

  final filteredAppointments = options.includeAppointments
      ? appointments
            .where(
              (appointment) =>
                  appointment.status != AppointmentStatus.cancelled &&
                  _inRange(appointment.scheduledAt, options.from, options.to),
            )
            .map(
              (appointment) => (
                appointment: appointment,
                questions: options.includeQuestions
                    ? List<AppointmentQuestion>.unmodifiable(
                        questionsByAppointment[appointment.id] ??
                            const <AppointmentQuestion>[],
                      )
                    : const <AppointmentQuestion>[],
              ),
            )
            .toList()
      : <({Appointment appointment, List<AppointmentQuestion> questions})>[];

  filteredAppointments.sort(
    (a, b) => a.appointment.scheduledAt.compareTo(b.appointment.scheduledAt),
  );

  return ReportData(
    displayName: displayName,
    pregnancy: pregnancy,
    generatedAt: now,
    measurements: List.unmodifiable(filteredMeasurements),
    appointments: List.unmodifiable(filteredAppointments),
    options: options,
  );
}

bool _inRange(DateTime value, DateTime from, DateTime to) {
  return !value.isBefore(from) && !value.isAfter(to);
}
