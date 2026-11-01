import 'package:intl/intl.dart';

import '../domain/measurement.dart';
import '../domain/measurement_type.dart';

/// Bir ölçümün kullanıcıya gösterilecek, yorumsuz metin değerini üretir.
String formatMeasurementValue(Measurement measurement) {
  switch (measurement.type) {
    case MeasurementType.weight:
      final value = measurement.weightKg!;
      return '${NumberFormat.decimalPattern('tr_TR').format(value)} kg';

    case MeasurementType.bloodPressure:
      final systolic = measurement.systolicMmhg!;
      final diastolic = measurement.diastolicMmhg!;
      final pulse = measurement.pulseBpm;
      final pressure = '$systolic/$diastolic mmHg';

      return pulse == null ? pressure : '$pressure · nabız $pulse';

    case MeasurementType.pulse:
      return '${measurement.pulseBpm!} atım/dk';

    case MeasurementType.bloodGlucose:
      final value = '${measurement.glucoseMgDl!} mg/dl';
      final context = measurement.glucoseContext;

      return context == null
          ? value
          : '$value · ${context.label.toLowerCase()}';
  }
}

/// Yerel ölçüm tarihini kısa Türkçe gün, ay ve saat biçiminde gösterir.
String formatMeasuredAt(DateTime local) {
  return DateFormat('d MMM HH:mm', 'tr_TR').format(local);
}
