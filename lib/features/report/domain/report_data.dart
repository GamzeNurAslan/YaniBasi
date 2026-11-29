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
    this.includeBirthPlan = false,
  }) : types = Set.unmodifiable(types);

  final DateTime from;
  final DateTime to;
  final Set<MeasurementType> types;
  final bool includeAppointments;
  final bool includeQuestions;

  /// YT6.3: "Doğum planı" bölümü (yerel veri; varsayılan kapalı).
  final bool includeBirthPlan;

  @override
  bool operator ==(Object other) {
    return other is ReportOptions &&
        other.from == from &&
        other.to == to &&
        other.includeAppointments == includeAppointments &&
        other.includeQuestions == includeQuestions &&
        other.includeBirthPlan == includeBirthPlan &&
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
    includeBirthPlan,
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
    this.birthPlan = const [],
    this.birthPlanNote,
  });

  final String? displayName;
  final GestationalAge? pregnancy;
  final DateTime generatedAt;
  final List<Measurement> measurements;
  final List<({Appointment appointment, List<AppointmentQuestion> questions})>
  appointments;
  final ReportOptions options;

  /// Doğum planının cevaplanan soruları (soru, seçenek); seçenek kapalıysa boş.
  final List<({String question, String answer})> birthPlan;

  /// Doğum planı notu; yoksa ya da seçenek kapalıysa `null`.
  final String? birthPlanNote;

  bool get hasBirthPlan => birthPlan.isNotEmpty || birthPlanNote != null;

  bool get isEmpty =>
      measurements.isEmpty && appointments.isEmpty && !hasBirthPlan;
}

ReportData buildReportData({
  required ReportOptions options,
  required DateTime now,
  String? displayName,
  GestationalAge? pregnancy,
  required List<Measurement> measurements,
  required List<Appointment> appointments,
  required Map<String, List<AppointmentQuestion>> questionsByAppointment,
  List<({String question, String answer})> birthPlan = const [],
  String? birthPlanNote,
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
    birthPlan: options.includeBirthPlan
        ? List.unmodifiable(birthPlan)
        : const [],
    birthPlanNote:
        options.includeBirthPlan && (birthPlanNote?.trim().isNotEmpty ?? false)
        ? birthPlanNote!.trim()
        : null,
  );
}

bool _inRange(DateTime value, DateTime from, DateTime to) {
  return !value.isBefore(from) && !value.isAfter(to);
}
