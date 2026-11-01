import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/features/symptoms/data/symptom_repository.dart';
import 'package:yanibasi_app/features/symptoms/domain/symptom_input.dart';
import 'package:yanibasi_app/features/symptoms/domain/symptom_log.dart';
import 'package:yanibasi_app/features/symptoms/domain/symptom_type.dart';

void main() {
  group('SymptomLog.fromJson (AC-1)', () {
    test('anahtar enum\'a, logged_at yerel saate çevrilir', () {
      final at = DateTime(2026, 11, 1, 8, 30);
      final log = SymptomLog.fromJson({
        'id': 's1',
        'symptom': 'back_pain',
        'severity': 3,
        'logged_at': at.toUtc().toIso8601String(),
        'note': 'Akşam arttı',
      });

      expect(log.id, 's1');
      expect(log.symptom, SymptomType.backPain);
      expect(log.severity, 3);
      expect(log.loggedAt, at);
      expect(log.loggedAt.isUtc, isFalse);
      expect(log.note, 'Akşam arttı');
    });

    test('bilinmeyen belirti ArgumentError', () {
      expect(
        () => SymptomLog.fromJson({
          'id': 's1',
          'symptom': 'Nausea',
          'severity': 1,
          'logged_at': '2026-11-01T08:00:00Z',
          'note': null,
        }),
        throwsArgumentError,
      );
    });
  });

  group('SymptomRepository.toWriteJson (AC-1)', () {
    test('UTC yazılır; id, user_id, pregnancy_id gönderilmez', () {
      final at = DateTime(2026, 11, 1, 8, 30);
      final json = SymptomRepository.toWriteJson(
        SymptomInput(
          symptom: SymptomType.abdominalPain,
          severity: 5,
          loggedAt: at,
          note: '  Not  ',
        ),
      );

      expect(
        json.keys,
        unorderedEquals(['symptom', 'severity', 'logged_at', 'note']),
      );
      expect(json['symptom'], 'abdominal_pain');
      expect(json['severity'], 5);
      expect((json['logged_at'] as String).endsWith('Z'), isTrue);
      expect(
        DateTime.parse(json['logged_at'] as String).isAtSameMomentAs(at),
        isTrue,
      );
      expect(json['note'], 'Not');
    });

    test('boş not null gider; gidiş-dönüş aynı kayıt', () {
      final input = SymptomInput(
        symptom: SymptomType.nausea,
        severity: 2,
        loggedAt: DateTime(2026, 10, 31, 23, 15),
        note: '   ',
      );
      final json = SymptomRepository.toWriteJson(input);
      expect(json['note'], isNull);

      final log = SymptomLog.fromJson({...json, 'id': 's2'});
      expect(log.symptom, input.symptom);
      expect(log.severity, input.severity);
      expect(log.loggedAt, input.loggedAt);
      expect(log.note, isNull);
    });
  });
}
