/// Belirti türleri. `dbValue` değerleri `symptom_logs.symptom` CHECK listesiyle
/// (data-model §5.8) aynı olmalı.
enum SymptomType {
  nausea('nausea', 'Bulantı'),
  vomiting('vomiting', 'Kusma'),
  headache('headache', 'Baş ağrısı'),
  backPain('back_pain', 'Bel/sırt ağrısı'),
  abdominalPain('abdominal_pain', 'Karın ağrısı'),
  fatigue('fatigue', 'Yorgunluk'),
  swelling('swelling', 'Şişlik (ödem)'),
  heartburn('heartburn', 'Mide yanması'),
  contractions('contractions', 'Kasılma'),
  other('other', 'Diğer');

  const SymptomType(this.dbValue, this.label);

  final String dbValue;
  final String label;

  /// Bilinmeyen değer `ArgumentError` fırlatır: sessizce varsayılana düşmez.
  static SymptomType fromDb(String value) {
    for (final type in values) {
      if (type.dbValue == value) return type;
    }
    throw ArgumentError.value(value, 'value', 'Bilinmeyen belirti türü');
  }
}
