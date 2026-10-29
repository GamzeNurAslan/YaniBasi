import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/features/measurements/domain/measurement_limits.dart';

/// `20.0` → `20`, `72.5` → `72.5` (SQL'deki yazımla aynı).
String _sql(num value) =>
    value == value.truncate() ? value.truncate().toString() : value.toString();

List<File> _createMigrations() =>
    Directory('supabase/migrations')
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('_create_health_measurements.sql'))
        .toList();

void main() {
  late String sql;

  setUpAll(() {
    final files = _createMigrations();
    sql = files.length == 1 ? files.single.readAsStringSync() : '';
  });

  test('tek bir create_health_measurements migration\'ı var', () {
    expect(_createMigrations(), hasLength(1));
  });

  final expected = {
    'kilo':
        'weight_kg between ${_sql(MeasurementLimits.weightKgMin)} and ${_sql(MeasurementLimits.weightKgMax)}',
    'sistolik':
        'systolic_mmhg between ${_sql(MeasurementLimits.systolicMin)} and ${_sql(MeasurementLimits.systolicMax)}',
    'diyastolik':
        'diastolic_mmhg between ${_sql(MeasurementLimits.diastolicMin)} and ${_sql(MeasurementLimits.diastolicMax)}',
    'nabız':
        'pulse_bpm between ${_sql(MeasurementLimits.pulseMin)} and ${_sql(MeasurementLimits.pulseMax)}',
    'kan şekeri':
        'glucose_mg_dl between ${_sql(MeasurementLimits.glucoseMin)} and ${_sql(MeasurementLimits.glucoseMax)}',
    'not': 'char_length(note) <= ${MeasurementLimits.noteMaxLength}',
  };

  for (final entry in expected.entries) {
    test('${entry.key} sınırı migration ile aynı', () {
      expect(sql, contains(entry.value));
    });
  }

  test('biçimlendirme: tam sayı ondalıksız yazılır', () {
    expect(_sql(20.0), '20');
    expect(_sql(72.5), '72.5');
  });
}
