/// Uygulamanın desteklediği sağlık ölçüm türleri.
enum MeasurementType {
  weight('weight'),
  bloodPressure('blood_pressure'),
  pulse('pulse'),
  bloodGlucose('blood_glucose');

  const MeasurementType(this.dbValue);

  /// Veritabanında saklanan sabit değer.
  final String dbValue;

  /// Kullanıcıya gösterilen Türkçe ölçüm adı.
  String get label => switch (this) {
    MeasurementType.weight => 'Kilo',
    MeasurementType.bloodPressure => 'Tansiyon',
    MeasurementType.pulse => 'Nabız',
    MeasurementType.bloodGlucose => 'Kan şekeri',
  };

  /// Veritabanı değerini ölçüm türüne dönüştürür.
  ///
  /// Bilinmeyen bir değer gelirse veri sözleşmesi bozulmuş demektir.
  static MeasurementType fromDb(String value) {
    for (final type in values) {
      if (type.dbValue == value) return type;
    }

    throw ArgumentError.value(value, 'value', 'Bilinmeyen ölçüm türü');
  }
}

/// Kan şekeri ölçümünün hangi koşulda alındığını belirtir.
enum GlucoseContext {
  fasting('fasting'),
  afterMeal('after_meal'),
  random('random');

  const GlucoseContext(this.dbValue);

  /// Veritabanında saklanan sabit değer.
  final String dbValue;

  /// Kullanıcıya gösterilen Türkçe bağlam adı.
  String get label => switch (this) {
    GlucoseContext.fasting => 'Açlık',
    GlucoseContext.afterMeal => 'Tokluk',
    GlucoseContext.random => 'Rastgele',
  };

  /// Veritabanı değerini kan şekeri bağlamına dönüştürür.
  ///
  /// Bilinmeyen bir değer gelirse veri sözleşmesi bozulmuş demektir.
  static GlucoseContext fromDb(String value) {
    for (final context in values) {
      if (context.dbValue == value) return context;
    }

    throw ArgumentError.value(value, 'value', 'Bilinmeyen kan şekeri bağlamı');
  }
}
