import '../../measurements/domain/measurement_input.dart';
import '../../measurements/domain/measurement_type.dart';

/// Aktarılabilecek tek ölçüm (ADR-007 "Health Connect davranışı").
class HealthReading {
  const HealthReading({
    required this.externalId,
    required this.type,
    required this.measuredAt,
    this.weightKg,
    this.systolicMmhg,
    this.diastolicMmhg,
    this.pulseBpm,
    this.glucoseMgDl,
    this.isRestingPulse = false,
    this.sourceApp = '',
    this.outOfRange = false,
    this.alreadyImported = false,
  });

  /// `<tür>:<Health Connect kayıt kimliği>`; tekrar kısıtı bununla çalışır.
  final String externalId;
  final MeasurementType type;
  final DateTime measuredAt;
  final double? weightKg;
  final int? systolicMmhg;
  final int? diastolicMmhg;
  final int? pulseBpm;
  final int? glucoseMgDl;
  final bool isRestingPulse;
  final String sourceApp;

  /// Elle girişteki aralıkların dışında: listede görünür, seçilemez.
  final bool outOfRange;

  /// Bu kullanıcıda daha önce aktarılmış: listede görünür, seçilemez.
  final bool alreadyImported;

  bool get selectable => !outOfRange && !alreadyImported;

  HealthReading markImported() => HealthReading(
    externalId: externalId,
    type: type,
    measuredAt: measuredAt,
    weightKg: weightKg,
    systolicMmhg: systolicMmhg,
    diastolicMmhg: diastolicMmhg,
    pulseBpm: pulseBpm,
    glucoseMgDl: glucoseMgDl,
    isRestingPulse: isRestingPulse,
    sourceApp: sourceApp,
    outOfRange: outOfRange,
    alreadyImported: true,
  );

  /// Kan şekerinde bağlam zorunludur (kullanıcı seçer; paket vermez).
  MeasurementInput toInput({GlucoseContext? glucoseContext}) {
    if (type == MeasurementType.bloodGlucose && glucoseContext == null) {
      throw ArgumentError.notNull('glucoseContext');
    }
    return MeasurementInput(
      type: type,
      measuredAt: measuredAt,
      weightKg: weightKg,
      systolicMmhg: systolicMmhg,
      diastolicMmhg: diastolicMmhg,
      pulseBpm: pulseBpm,
      glucoseMgDl: glucoseMgDl,
      glucoseContext: glucoseContext,
    );
  }
}
