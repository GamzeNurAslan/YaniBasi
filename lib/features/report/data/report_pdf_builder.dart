import 'dart:typed_data';

import 'package:pdf/widgets.dart' as pw;
import 'package:yanibasi_app/features/report/domain/report_data.dart';
import 'package:yanibasi_app/features/report/domain/report_format.dart';

/// Raporu cihazda PDF'e çevirir; içerik ekran önizlemesiyle aynı sıradadır.
/// Fontlar çağıran tarafta yüklenir (Türkçe karakterler için Noto Sans).
Future<Uint8List> buildReportPdf(
  ReportData data, {
  required pw.Font regular,
  required pw.Font bold,
}) async {
  final doc = pw.Document(
    title: 'Yanıbaşı kişisel kayıt özeti',
    theme: pw.ThemeData.withFont(base: regular, bold: bold),
  );
  final pregnancy = data.pregnancy;

  doc.addPage(
    pw.MultiPage(
      footer: (context) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'Bu rapor kişisel kayıtlardan oluşturulmuştur, '
            'tıbbi değerlendirme içermez.',
            style: const pw.TextStyle(fontSize: 9),
          ),
          pw.Text(
            'Sayfa ${context.pageNumber} / ${context.pagesCount}',
            style: const pw.TextStyle(fontSize: 9),
          ),
        ],
      ),
      build: (context) => [
        pw.Text(
          'Yanıbaşı kişisel kayıt özeti',
          style: pw.TextStyle(font: bold, fontSize: 20),
        ),
        pw.SizedBox(height: 12),
        pw.Text('Oluşturulma tarihi: ${formatReportDate(data.generatedAt)}'),
        if (data.displayName case final name?) pw.Text('Ad: $name'),
        if (pregnancy != null) ...[
          pw.Text('Gebelik: ${pregnancy.weeks} hafta ${pregnancy.days} gün'),
          pw.Text('Tahmini doğum tarihi: ${formatReportDate(pregnancy.edd)}'),
        ],
        pw.Text(
          'Aralık: ${formatReportDate(data.options.from)} - '
          '${formatReportDate(data.options.to)}',
        ),
        if (data.measurements.isNotEmpty) ...[
          pw.SizedBox(height: 16),
          pw.Text('Ölçümler', style: pw.TextStyle(font: bold, fontSize: 16)),
          pw.SizedBox(height: 8),
          pw.TableHelper.fromTextArray(
            headers: const ['Tür', 'Tarih', 'Değer'],
            data: [
              for (final m in data.measurements)
                [
                  m.type.label,
                  formatReportDate(m.measuredAt),
                  reportMeasurementValue(m),
                ],
            ],
            headerStyle: pw.TextStyle(font: bold),
            cellStyle: pw.TextStyle(font: regular),
          ),
        ],
        if (data.appointments.isNotEmpty) ...[
          pw.SizedBox(height: 16),
          pw.Text('Randevular', style: pw.TextStyle(font: bold, fontSize: 16)),
          pw.SizedBox(height: 8),
          for (final entry in data.appointments)
            pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 10),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    entry.appointment.title,
                    style: pw.TextStyle(font: bold),
                  ),
                  pw.Text(formatReportDate(entry.appointment.scheduledAt)),
                  for (final question in entry.questions) ...[
                    pw.SizedBox(height: 4),
                    pw.Text(question.question),
                    if (question.answerNote case final note?)
                      pw.Text('Not: $note'),
                  ],
                ],
              ),
            ),
        ],
        if (data.hasBirthPlan) ...[
          pw.SizedBox(height: 16),
          pw.Text('Doğum planı', style: pw.TextStyle(font: bold, fontSize: 16)),
          pw.SizedBox(height: 8),
          for (final line in reportBirthPlanLines(data)) pw.Text(line),
        ],
      ],
    ),
  );

  return doc.save();
}
