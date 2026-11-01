import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/features/symptoms/domain/symptom_type.dart';
import 'package:yanibasi_app/features/symptoms/domain/symptom_validators.dart';

void main() {
  test('dbValue değerleri data-model §5.8 CHECK listesiyle aynı', () {
    expect(SymptomType.values.map((t) => t.dbValue).toList(), [
      'nausea',
      'vomiting',
      'headache',
      'back_pain',
      'abdominal_pain',
      'fatigue',
      'swelling',
      'heartburn',
      'contractions',
      'other',
    ]);
  });

  test('fromDb gidiş-dönüş', () {
    for (final type in SymptomType.values) {
      expect(SymptomType.fromDb(type.dbValue), type);
    }
  });

  test('fromDb bilinmeyen değerde hata verir', () {
    expect(() => SymptomType.fromDb('fever'), throwsArgumentError);
  });

  test('etiketler Türkçe', () {
    expect(SymptomType.nausea.label, 'Bulantı');
    expect(SymptomType.backPain.label, 'Bel/sırt ağrısı');
    expect(SymptomType.swelling.label, 'Şişlik (ödem)');
  });

  test('not doğrulayıcı: 500 geçer, 501 reddedilir', () {
    expect(symptomNoteError('a' * 500), isNull);
    expect(symptomNoteError('a' * 501), 'Not en fazla 500 karakter olabilir.');
  });
}
