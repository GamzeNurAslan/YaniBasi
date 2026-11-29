/// Telefondan okunan tek kilo değeri (yerel saat).
class WeightSample {
  const WeightSample({required this.measuredAt, required this.weightKg});

  final DateTime measuredAt;
  final double weightKg;

  @override
  bool operator ==(Object other) =>
      other is WeightSample &&
      other.measuredAt == measuredAt &&
      other.weightKg == weightKg;

  @override
  int get hashCode => Object.hash(measuredAt, weightKg);
}
