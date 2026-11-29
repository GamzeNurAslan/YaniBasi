import '../../measurements/domain/measurement_type.dart';
import '../domain/health_point.dart';
import 'health_connect_data_source.dart';

/// Uydurma Health Connect verisi: emülatör/demo kaynağı ve testlerin sahtesi.
/// Dört tür; ayrıca aktarılmaması gereken bir nabız serisi içerir.
class FakeHealthConnectDataSource implements HealthConnectDataSource {
  FakeHealthConnectDataSource({
    DateTime? now,
    List<HealthPoint>? points,
    this.available = true,
    this.permissionGranted = true,
    this.granted,
    this.liveHeartRate = 0,
  }) : points = points ?? (now == null ? const [] : demoPoints(now));

  final List<HealthPoint> points;
  bool available;
  bool permissionGranted;

  /// YT12: izin verilmiş türler; verilmezse izin varken hepsi, yokken hiçbiri.
  Set<MeasurementType>? granted;

  /// YT-S4 cihaz denemesi: 0'dan büyükse okunan aralığın son 15 dakikasına
  /// dakikada bir bu değerde nabız örneği eklenir (`--dart-define=
  /// HEALTH_FAKE_HR=130`). Gerçek nabız verisi yerine uyarıyı denemek içindir;
  /// seri olduğu için aktarım listesinde görünmez. Varsayılan kapalı.
  final int liveHeartRate;

  Object? errorToThrow;

  int readCalls = 0;
  DateTime? lastFrom;
  DateTime? lastTo;

  static List<HealthPoint> demoPoints(DateTime now) {
    DateTime at(int daysAgo, int hour) =>
        DateTime(now.year, now.month, now.day - daysAgo, hour);
    const app = 'com.sec.android.app.shealth';
    HealthPoint p(HealthPointKind kind, String id, DateTime at, double v) =>
        HealthPoint(kind: kind, recordId: id, at: at, value: v, sourceApp: app);
    return [
      p(HealthPointKind.weight, 'demo-w1', at(7, 8), 66.2),
      p(HealthPointKind.weight, 'demo-w2', at(1, 8), 66.5),
      p(HealthPointKind.systolic, 'demo-bp1', at(2, 9), 112),
      p(HealthPointKind.diastolic, 'demo-bp1', at(2, 9), 72),
      p(HealthPointKind.glucose, 'demo-bg1', at(3, 8), 88),
      p(HealthPointKind.restingHeartRate, 'demo-rhr1', at(1, 7), 74),
      p(HealthPointKind.heartRate, 'demo-hr1', at(4, 18), 80),
      // Saatin sürekli takibi: üç örnekli seri, listede görünmemeli.
      p(HealthPointKind.heartRate, 'demo-hrs', at(5, 10), 91),
      p(HealthPointKind.heartRate, 'demo-hrs', at(5, 11), 95),
      p(HealthPointKind.heartRate, 'demo-hrs', at(5, 12), 93),
    ];
  }

  @override
  bool get isFake => true;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<bool> ensurePermissions() async => permissionGranted;

  @override
  Future<Set<MeasurementType>> grantedTypes() async {
    if (!available) return {};
    return granted ?? (permissionGranted ? MeasurementType.values.toSet() : {});
  }

  @override
  Future<List<HealthPoint>> readPoints({
    required DateTime from,
    required DateTime to,
  }) async {
    readCalls++;
    lastFrom = from;
    lastTo = to;
    final error = errorToThrow;
    if (error != null) throw error;
    return [
      for (final p in points)
        if (!p.at.isBefore(from) && !p.at.isAfter(to)) p,
      if (liveHeartRate > 0)
        for (var m = 14; m >= 0; m--)
          if (to.subtract(Duration(minutes: m)) case final at
              when !at.isBefore(from))
            HealthPoint(
              kind: HealthPointKind.heartRate,
              recordId: 'demo-live-hr',
              at: at,
              value: liveHeartRate.toDouble(),
              sourceApp: 'com.sec.android.app.shealth',
            ),
    ];
  }
}
