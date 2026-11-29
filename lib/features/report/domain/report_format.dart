import 'package:yanibasi_app/features/measurements/domain/measurement.dart';
import 'package:yanibasi_app/features/measurements/domain/measurement_type.dart';
import 'package:yanibasi_app/features/report/domain/report_data.dart';

/// Rapor ekranı ve PDF'in ortak biçimleri: GG.AA.YYYY ve ölçüm değeri + birim.
String formatReportDate(DateTime date) {
  return '${date.day.toString().padLeft(2, '0')}.'
      '${date.month.toString().padLeft(2, '0')}.'
      '${date.year}';
}

String reportMeasurementValue(Measurement measurement) {
  return switch (measurement.type) {
    MeasurementType.weight =>
      measurement.weightKg == null ? '-' : '${measurement.weightKg} kg',
    MeasurementType.bloodPressure =>
      '${measurement.systolicMmhg ?? '-'} / '
          '${measurement.diastolicMmhg ?? '-'} mmHg',
    MeasurementType.pulse =>
      measurement.pulseBpm == null ? '-' : '${measurement.pulseBpm} bpm',
    MeasurementType.bloodGlucose =>
      measurement.glucoseMgDl == null
          ? '-'
          : '${measurement.glucoseMgDl} mg/dL'
                '${measurement.glucoseContext == null ? '' : ' (${measurement.glucoseContext!.label})'}',
  };
}

/// Doğum planı bölümünün satırları (YT6.3): "Soru: Seçenek", not varsa son
/// satır "Not: …". Seçenek kapalıysa boş. PDF ve önizleme aynı satırları
/// kullanır.
List<String> reportBirthPlanLines(ReportData data) => [
  for (final item in data.birthPlan) '${item.question}: ${item.answer}',
  if (data.birthPlanNote case final note?) 'Not: $note',
];
