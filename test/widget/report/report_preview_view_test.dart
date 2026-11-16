import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/features/appointments/domain/appointment.dart';
import 'package:yanibasi_app/features/appointments/domain/appointment_question.dart';
import 'package:yanibasi_app/features/measurements/domain/measurement.dart';
import 'package:yanibasi_app/features/measurements/domain/measurement_type.dart';
import 'package:yanibasi_app/features/report/domain/report_data.dart';
import 'package:yanibasi_app/features/report/presentation/report_preview_view.dart';

void main() {
  ReportOptions makeOptions() {
    return ReportOptions(
      from: DateTime(2026, 5, 1),
      to: DateTime(2026, 5, 31),
      types: MeasurementType.values.toSet(),
      includeAppointments: true,
      includeQuestions: true,
    );
  }

  ReportData emptyReport() {
    return ReportData(
      displayName: null,
      pregnancy: null,
      generatedAt: DateTime(2026, 5, 31),
      measurements: const [],
      appointments: const [],
      options: makeOptions(),
    );
  }

  ReportData filledReport() {
    final appointment = Appointment(
      id: 'appointment-1',
      pregnancyId: 'pregnancy-1',
      title: 'Doktor kontrolü',
      scheduledAt: DateTime(2026, 5, 12),
      status: AppointmentStatus.planned,
      notes: 'Bu not raporda görünmemeli',
    );

    return ReportData(
      displayName: 'Gamze Nur Aslan',
      pregnancy: null,
      generatedAt: DateTime(2026, 5, 31),
      measurements: [
        Measurement(
          id: 'measurement-1',
          pregnancyId: 'pregnancy-1',
          type: MeasurementType.weight,
          measuredAt: DateTime(2026, 5, 10),
          weightKg: 68.5,
        ),
      ],
      appointments: [
        (
          appointment: appointment,
          questions: [
            AppointmentQuestion(
              id: 'question-1',
              appointmentId: 'appointment-1',
              question: 'Bu değer normal mi?',
              isAsked: true,
              position: 0,
              answerNote: 'Doktor yanıtı',
            ),
          ],
        ),
      ],
      options: makeOptions(),
    );
  }

  testWidgets('boş raporda EmptyState görünür ve paylaş devre dışıdır', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ReportPreviewView(data: emptyReport(), onShare: () {}),
      ),
    );

    expect(find.text('Bu aralıkta kayıt yok.'), findsOneWidget);
    expect(find.text('Paylaş'), findsOneWidget);

    final button = tester.widget<FilledButton>(find.byType(FilledButton));

    expect(button.onPressed, isNull);
  });

  testWidgets('dolu rapor bilgileri görünür', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ReportPreviewView(data: filledReport(), onShare: () {}),
      ),
    );

    expect(find.text('Yanıbaşı kişisel kayıt özeti'), findsOneWidget);
    expect(find.text('Ad: Gamze Nur Aslan'), findsOneWidget);
    expect(find.text('Ölçümler'), findsOneWidget);
    expect(find.text('Kilo'), findsOneWidget);
    expect(find.text('68.5 kg'), findsOneWidget);
    expect(find.text('Randevular'), findsOneWidget);
    expect(find.text('Doktor kontrolü'), findsOneWidget);
    expect(find.text('Bu değer normal mi?'), findsOneWidget);
    expect(find.text('Yanıt: Doktor yanıtı'), findsOneWidget);
    expect(
      find.text(
        'Bu rapor kişisel kayıtlardan oluşturulmuştur, '
        'tıbbi değerlendirme içermez.',
      ),
      findsOneWidget,
    );

    expect(find.text('Bu not raporda görünmemeli'), findsNothing);
    expect(find.text('user-123'), findsNothing);
  });

  testWidgets('dolu raporda paylaş callbacki çalışır', (tester) async {
    var shared = false;

    await tester.pumpWidget(
      MaterialApp(
        home: ReportPreviewView(
          data: filledReport(),
          onShare: () => shared = true,
        ),
      ),
    );

    await tester.tap(find.text('Paylaş'));
    await tester.pump();

    expect(shared, isTrue);
  });

  testWidgets('oluşturuluyor durumunda paylaş devre dışıdır', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ReportPreviewView(
          data: filledReport(),
          onShare: () {},
          isGenerating: true,
        ),
      ),
    );

    final button = tester.widget<FilledButton>(find.byType(FilledButton));

    expect(button.onPressed, isNull);
    expect(find.bySemanticsLabel('Yükleniyor'), findsOneWidget);
  });
}
