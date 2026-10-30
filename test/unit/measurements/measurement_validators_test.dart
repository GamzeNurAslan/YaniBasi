import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/features/measurements/domain/measurement_limits.dart';
import 'package:yanibasi_app/features/measurements/domain/measurement_validators.dart';

void main() {
  const empty = 'Bu alanı doldur.';
  const notNumber = 'Geçerli bir sayı gir.';
  const outOfRange = 'Bu değer geçerli bir ölçüm aralığında değil, kontrol et.';

  group('parseDecimal', () {
    test('virgül ve nokta', () {
      expect(parseDecimal('72,5'), 72.5);
      expect(parseDecimal('72.5'), 72.5);
      expect(parseDecimal(' 65,5 '), 65.5);
      expect(parseDecimal('70'), 70.0);
      expect(parseDecimal('65,55'), 65.55);
    });
    test('geçersiz girdi null', () {
      for (final s in [
        '',
        ' ',
        'abc',
        '1e2',
        '-5',
        '7,2,1',
        '7,',
        ',5',
        '65,555',
      ]) {
        expect(parseDecimal(s), isNull, reason: s);
      }
    });
  });

  group('weightError', () {
    test('sınırlar', () {
      expect(weightError('20'), isNull);
      expect(weightError('300'), isNull);
      expect(weightError('19,9'), outOfRange);
      expect(weightError('300,1'), outOfRange);
      expect(weightError('65,5'), isNull);
    });
    test('sınırlar MeasurementLimits ile aynı', () {
      expect(weightError('${MeasurementLimits.weightKgMin}'), isNull);
      expect(weightError('${MeasurementLimits.weightKgMax}'), isNull);
    });
    test('boş ve sayı değil', () {
      expect(weightError(''), empty);
      expect(weightError('abc'), notNumber);
    });
  });

  void integerGroup(
    String name,
    String? Function(String) fn,
    int min,
    int max,
  ) {
    group(name, () {
      test('alt−1, alt, üst, üst+1', () {
        expect(fn('${min - 1}'), outOfRange);
        expect(fn('$min'), isNull);
        expect(fn('$max'), isNull);
        expect(fn('${max + 1}'), outOfRange);
      });
      test('boş, sayı değil, ondalık', () {
        expect(fn(''), empty);
        expect(fn('abc'), notNumber);
        expect(fn('72,5'), notNumber);
        expect(fn('72.5'), notNumber);
      });
    });
  }

  integerGroup(
    'systolicError',
    systolicError,
    MeasurementLimits.systolicMin,
    MeasurementLimits.systolicMax,
  );
  integerGroup(
    'diastolicError',
    diastolicError,
    MeasurementLimits.diastolicMin,
    MeasurementLimits.diastolicMax,
  );
  integerGroup(
    'pulseError',
    pulseError,
    MeasurementLimits.pulseMin,
    MeasurementLimits.pulseMax,
  );
  integerGroup(
    'glucoseError',
    glucoseError,
    MeasurementLimits.glucoseMin,
    MeasurementLimits.glucoseMax,
  );

  group('optionalPulseError', () {
    test('boş geçerli, dolu ise aralık denetlenir', () {
      expect(optionalPulseError(''), isNull);
      expect(optionalPulseError('  '), isNull);
      expect(optionalPulseError('72'), isNull);
      expect(optionalPulseError('29'), outOfRange);
    });
  });

  group('parseInteger', () {
    test('yalnızca rakam', () {
      expect(parseInteger(' 120 '), 120);
      expect(parseInteger('12,5'), isNull);
      expect(parseInteger('-3'), isNull);
      expect(parseInteger(''), isNull);
    });
  });

  group('bloodPressurePairError', () {
    const msg = 'Büyük tansiyon küçük tansiyondan büyük olmalı.';
    test('büyük <= küçük', () {
      expect(bloodPressurePairError(120, 120), msg);
      expect(bloodPressurePairError(110, 120), msg);
    });
    test('geçerli ve eksik', () {
      expect(bloodPressurePairError(120, 80), isNull);
      expect(bloodPressurePairError(null, 80), isNull);
      expect(bloodPressurePairError(120, null), isNull);
    });
  });

  group('noteError', () {
    test('sınır', () {
      expect(noteError(null), isNull);
      expect(noteError(''), isNull);
      expect(noteError('a' * 500), isNull);
      expect(noteError('a' * 501), 'Not en fazla 500 karakter olabilir.');
    });
  });

  group('measuredAtError', () {
    final now = DateTime(2026, 11, 3, 10, 30);
    test('şimdi geçerli, gelecek değil', () {
      expect(measuredAtError(now, now: now), isNull);
      expect(measuredAtError(DateTime(2026, 11, 3, 9), now: now), isNull);
      expect(
        measuredAtError(now.add(const Duration(minutes: 1)), now: now),
        'Gelecekteki bir zaman seçilemez.',
      );
    });
  });
}
