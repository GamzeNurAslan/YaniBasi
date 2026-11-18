import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/features/measurements/domain/measurement.dart';
import 'package:yanibasi_app/features/measurements/domain/measurement_type.dart';
import 'package:yanibasi_app/features/report/domain/report_format.dart';

Measurement _glucose(GlucoseContext? context) => Measurement(
  id: 'm1',
  pregnancyId: 'p1',
  type: MeasurementType.bloodGlucose,
  measuredAt: DateTime(2026, 11, 10, 8),
  glucoseMgDl: 95,
  glucoseContext: context,
);

void main() {
  test('kan şekeri değeri ölçüm koşuluyla yazılır (BY5.2 B3)', () {
    expect(
      reportMeasurementValue(_glucose(GlucoseContext.fasting)),
      '95 mg/dL (Açlık)',
    );
  });

  test('koşul yoksa yalnızca değer ve birim yazılır', () {
    expect(reportMeasurementValue(_glucose(null)), '95 mg/dL');
  });
}
