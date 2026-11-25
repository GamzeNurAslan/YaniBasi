import '../domain/weight_sample.dart';
import 'health_connect_data_source.dart';

/// Uydurma kilo verisi: prototipin varsayılan kaynağı ve testlerin sahtesi.
class FakeHealthConnectDataSource implements HealthConnectDataSource {
  FakeHealthConnectDataSource({
    DateTime? now,
    List<WeightSample>? samples,
    this.available = true,
    this.permissionGranted = true,
  }) : samples = samples ?? (now == null ? const [] : _demoSamples(now));

  final List<WeightSample> samples;
  bool available;
  bool permissionGranted;
  Object? errorToThrow;

  int readCalls = 0;
  DateTime? lastFrom;
  DateTime? lastTo;

  static List<WeightSample> _demoSamples(DateTime now) {
    DateTime at(int daysAgo) =>
        DateTime(now.year, now.month, now.day - daysAgo, 8);
    return [
      WeightSample(measuredAt: at(14), weightKg: 65.8),
      WeightSample(measuredAt: at(7), weightKg: 66.2),
      WeightSample(measuredAt: at(1), weightKg: 66.5),
    ];
  }

  @override
  bool get isFake => true;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<bool> ensureWeightPermission() async => permissionGranted;

  @override
  Future<List<WeightSample>> readWeights({
    required DateTime from,
    required DateTime to,
  }) async {
    readCalls++;
    lastFrom = from;
    lastTo = to;
    final error = errorToThrow;
    if (error != null) throw error;
    return [
      for (final s in samples)
        if (!s.measuredAt.isBefore(from) && !s.measuredAt.isAfter(to)) s,
    ];
  }
}
