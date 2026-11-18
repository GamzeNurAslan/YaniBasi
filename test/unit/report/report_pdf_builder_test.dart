import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:yanibasi_app/features/appointments/domain/appointment.dart';
import 'package:yanibasi_app/features/appointments/domain/appointment_question.dart';
import 'package:yanibasi_app/features/measurements/domain/measurement.dart';
import 'package:yanibasi_app/features/measurements/domain/measurement_type.dart';
import 'package:yanibasi_app/features/report/data/report_pdf_builder.dart';
import 'package:yanibasi_app/features/report/domain/report_data.dart';

pw.Font _font(String name) => pw.Font.ttf(
  File('assets/fonts/$name').readAsBytesSync().buffer.asByteData(),
);

ReportOptions _options() => ReportOptions(
  from: DateTime(2026, 11, 1),
  to: DateTime(2026, 11, 18),
  types: MeasurementType.values.toSet(),
  includeAppointments: true,
  includeQuestions: true,
);

void main() {
  late pw.Font regular;
  late pw.Font bold;

  setUpAll(() {
    regular = _font('NotoSans-Regular.ttf');
    bold = _font('NotoSans-Bold.ttf');
  });

  test('boş rapor da %PDF ile başlayan baytlar üretir (AC-1)', () async {
    final bytes = await buildReportPdf(
      ReportData(
        displayName: null,
        pregnancy: null,
        generatedAt: DateTime(2026, 11, 18),
        measurements: const [],
        appointments: const [],
        options: _options(),
      ),
      regular: regular,
      bold: bold,
    );

    expect(ascii.decode(bytes.sublist(0, 4)), '%PDF');
  });

  test('Türkçe karakterli içerikle PDF üretilir (AC-1, AC-2)', () async {
    final bytes = await buildReportPdf(
      ReportData(
        displayName: 'Çağla Öğüt İşık',
        pregnancy: null,
        generatedAt: DateTime(2026, 11, 18),
        measurements: [
          Measurement(
            id: 'm1',
            pregnancyId: 'p1',
            type: MeasurementType.weight,
            measuredAt: DateTime(2026, 11, 10, 8),
            weightKg: 65,
          ),
        ],
        appointments: [
          (
            appointment: Appointment(
              id: 'a1',
              pregnancyId: 'p1',
              title: 'Şeker yükleme kontrolü',
              scheduledAt: DateTime(2026, 11, 12, 14),
              status: AppointmentStatus.planned,
            ),
            questions: const [
              AppointmentQuestion(
                id: 'q1',
                appointmentId: 'a1',
                question: 'Ğ ş ı İ ö ü ç soruları',
                isAsked: false,
                position: 0,
              ),
            ],
          ),
        ],
        options: _options(),
      ),
      regular: regular,
      bold: bold,
    );

    expect(ascii.decode(bytes.sublist(0, 4)), '%PDF');
    expect(bytes.length, greaterThan(1000));
  });
}
