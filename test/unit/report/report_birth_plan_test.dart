import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:yanibasi_app/features/measurements/domain/measurement_type.dart';
import 'package:yanibasi_app/features/report/data/report_pdf_builder.dart';
import 'package:yanibasi_app/features/report/domain/report_data.dart';
import 'package:yanibasi_app/features/report/domain/report_format.dart';
import 'package:yanibasi_app/features/tools/domain/local_models.dart';

/// YT6.3: doğum planı raporda.
ReportOptions options({bool birthPlan = false}) => ReportOptions(
  from: DateTime(2026, 11, 1),
  to: DateTime(2026, 11, 29, 23, 59),
  types: MeasurementType.values.toSet(),
  includeAppointments: false,
  includeQuestions: false,
  includeBirthPlan: birthPlan,
);

ReportData data({required bool birthPlan, String? note = 'Loş ışık'}) =>
    buildReportData(
      options: options(birthPlan: birthPlan),
      now: DateTime(2026, 11, 29, 10),
      measurements: const [],
      appointments: const [],
      questionsByAppointment: const {},
      birthPlan: const [
        (question: 'Ortam isteğim', answer: 'Sakin ve loş'),
        (question: 'Bebekle ilk temas', answer: 'Hemen kucağıma almak isterim'),
      ],
      birthPlanNote: note,
    );

void main() {
  test('anahtar kapalıyken bölüm yok', () {
    final d = data(birthPlan: false);
    expect(d.hasBirthPlan, isFalse);
    expect(reportBirthPlanLines(d), isEmpty);
    expect(d.isEmpty, isTrue);
  });

  test('anahtar açıkken "Soru: Seçenek" satırları ve not son satırda', () {
    final d = data(birthPlan: true);
    expect(reportBirthPlanLines(d), [
      'Ortam isteğim: Sakin ve loş',
      'Bebekle ilk temas: Hemen kucağıma almak isterim',
      'Not: Loş ışık',
    ]);
    // Yalnızca doğum planı varsa rapor boş sayılmaz.
    expect(d.isEmpty, isFalse);
  });

  test('boş not satır üretmez', () {
    expect(reportBirthPlanLines(data(birthPlan: true, note: '  ')).length, 2);
  });

  test('seçenek eşitliği includeBirthPlan alanını içerir', () {
    expect(options(birthPlan: true) == options(birthPlan: false), isFalse);
    expect(options(birthPlan: true), options(birthPlan: true));
    expect(
      options(birthPlan: true).hashCode,
      options(birthPlan: true).hashCode,
    );
  });

  test(
    'PDF: açıkken bölüm eklenir (çıktı büyür), kapalıyken eklenmez',
    () async {
      pw.Font font(String n) => pw.Font.ttf(
        File('assets/fonts/$n').readAsBytesSync().buffer.asByteData(),
      );
      final regular = font('NotoSans-Regular.ttf');
      final bold = font('NotoSans-Bold.ttf');
      final off = await buildReportPdf(
        data(birthPlan: false),
        regular: regular,
        bold: bold,
      );
      final on = await buildReportPdf(
        data(birthPlan: true),
        regular: regular,
        bold: bold,
      );
      expect(on.length, greaterThan(off.length));
    },
  );

  test(
    'BirthPlan: eski JSON includeInReport olmadan false; yeni JSON gidip gelir',
    () {
      final old = BirthPlan.fromJsonString(
        '{"choices":{"atmosphere":"Müzik"},"note":"x"}',
      );
      expect(old.includeInReport, isFalse);
      expect(old.answered, 1);
      final on = old.withIncludeInReport(true);
      final back = BirthPlan.fromJsonString(on.toJsonString());
      expect(back.includeInReport, isTrue);
      expect(back.choices, {'atmosphere': 'Müzik'});
      expect(back.note, 'x');
      // Seçim ve not değişince anahtar korunur.
      expect(back.choose('photos', 'İstiyorum').includeInReport, isTrue);
      expect(back.withNote('y').includeInReport, isTrue);
    },
  );
}
