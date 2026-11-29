import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:health/health.dart';

import '../../../core/time/clock.dart';
import '../domain/weight_sample.dart';
import 'fake_health_connect_data_source.dart';

/// Telefondaki sağlık verisinin kaynağı. Yalnızca kilo okur, yazmaz.
abstract interface class HealthConnectDataSource {
  /// Uydurma veri mi (ekranda belirtilir)?
  bool get isFake;

  Future<bool> isAvailable();

  /// İzin yoksa ister; sonuçta izin varsa `true`.
  Future<bool> ensureWeightPermission();

  Future<List<WeightSample>> readWeights({
    required DateTime from,
    required DateTime to,
  });
}

/// Gerçek Health Connect (Android). Yalnızca
/// `--dart-define=HEALTH_SOURCE=health_connect` ile kullanılır.
class DeviceHealthConnectDataSource implements HealthConnectDataSource {
  DeviceHealthConnectDataSource([Health? health])
    : _health = health ?? Health();

  final Health _health;
  bool _configured = false;

  static const _types = [HealthDataType.WEIGHT];
  static const _access = [HealthDataAccess.READ];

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
  Future<bool> ensureWeightPermission() async {
    await _configure();
    if (await _health.hasPermissions(_types, permissions: _access) ?? false) {
      return true;
    }
    return _health.requestAuthorization(_types, permissions: _access);
  }

  @override
  Future<List<WeightSample>> readWeights({
    required DateTime from,
    required DateTime to,
  }) async {
    await _configure();
    final points = await _health.getHealthDataFromTypes(
      types: _types,
      startTime: from,
      endTime: to,
      preferredUnits: const {HealthDataType.WEIGHT: HealthDataUnit.KILOGRAM},
    );
    return [
      for (final point in points)
        if (point.value case final NumericHealthValue value)
          WeightSample(
            measuredAt: point.dateFrom.toLocal(),
            weightKg: value.numericValue.toDouble(),
          ),
    ];
  }
}

const _source = String.fromEnvironment('HEALTH_SOURCE');

/// Varsayılan uydurma kaynaktır: projede yalnızca sentetik veri kullanılır.
final healthConnectDataSourceProvider = Provider<HealthConnectDataSource>(
  (ref) => _source == 'health_connect'
      ? DeviceHealthConnectDataSource()
      : FakeHealthConnectDataSource(now: ref.watch(clockProvider).now()),
);
