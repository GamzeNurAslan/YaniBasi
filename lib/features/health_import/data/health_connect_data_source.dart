import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:health/health.dart';

import '../../../core/time/clock.dart';
import '../domain/health_point.dart';
import 'fake_health_connect_data_source.dart';

/// Telefondaki sağlık verisinin kaynağı. Yalnızca okur, yazmaz (ADR-007).
abstract interface class HealthConnectDataSource {
  /// Uydurma veri mi (ekranda belirtilir)?
  bool get isFake;

  Future<bool> isAvailable();

  /// İzin yoksa ister; sonuçta okuma izinleri varsa `true`.
  Future<bool> ensurePermissions();

  Future<List<HealthPoint>> readPoints({
    required DateTime from,
    required DateTime to,
  });
}

/// Gerçek Health Connect (Android). `--dart-define=HEALTH_SOURCE=fake`
/// verilmedikçe kullanılır.
class DeviceHealthConnectDataSource implements HealthConnectDataSource {
  DeviceHealthConnectDataSource([Health? health])
    : _health = health ?? Health();

  final Health _health;
  bool _configured = false;

  /// Manifestteki okuma izinleriyle aynı (BT7.H4): READ_WEIGHT,
  /// READ_BLOOD_PRESSURE, READ_BLOOD_GLUCOSE, READ_HEART_RATE,
  /// READ_RESTING_HEART_RATE.
  static const _kinds = {
    HealthDataType.WEIGHT: HealthPointKind.weight,
    HealthDataType.BLOOD_PRESSURE_SYSTOLIC: HealthPointKind.systolic,
    HealthDataType.BLOOD_PRESSURE_DIASTOLIC: HealthPointKind.diastolic,
    HealthDataType.BLOOD_GLUCOSE: HealthPointKind.glucose,
    HealthDataType.HEART_RATE: HealthPointKind.heartRate,
    HealthDataType.RESTING_HEART_RATE: HealthPointKind.restingHeartRate,
  };

  static final _types = _kinds.keys.toList();
  static final _access = [for (final _ in _types) HealthDataAccess.READ];

  Future<void> _configure() async {
    if (_configured) return;
    await _health.configure();
    _configured = true;
  }

  @override
  bool get isFake => false;

  @override
  Future<bool> isAvailable() async {
    await _configure();
    return _health.isHealthConnectAvailable();
  }

  @override
  Future<bool> ensurePermissions() async {
    await _configure();
    if (await _health.hasPermissions(_types, permissions: _access) ?? false) {
      return true;
    }
    return _health.requestAuthorization(_types, permissions: _access);
  }

  @override
  Future<List<HealthPoint>> readPoints({
    required DateTime from,
    required DateTime to,
  }) async {
    await _configure();
    final points = await _health.getHealthDataFromTypes(
      types: _types,
      startTime: from,
      endTime: to,
      preferredUnits: const {
        HealthDataType.WEIGHT: HealthDataUnit.KILOGRAM,
        HealthDataType.BLOOD_GLUCOSE: HealthDataUnit.MILLIGRAM_PER_DECILITER,
      },
    );
    return [
      for (final point in points)
        if ((_kinds[point.type], point.value) case (
          final HealthPointKind kind,
          final NumericHealthValue value,
        ))
          HealthPoint(
            kind: kind,
            recordId: point.uuid,
            at: point.dateFrom.toLocal(),
            value: value.numericValue.toDouble(),
            sourceApp: point.sourceName,
          ),
    ];
  }
}

const _source = String.fromEnvironment('HEALTH_SOURCE');

/// Varsayılan gerçek Health Connect; emülatör ve demo için
/// `--dart-define=HEALTH_SOURCE=fake` uydurma veriyi açar (BT7.H4).
final healthConnectDataSourceProvider = Provider<HealthConnectDataSource>(
  (ref) => _source == 'fake'
      ? FakeHealthConnectDataSource(now: ref.watch(clockProvider).now())
      : DeviceHealthConnectDataSource(),
);
