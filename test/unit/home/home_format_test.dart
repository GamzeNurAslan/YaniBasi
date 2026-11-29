import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/features/home/domain/home_format.dart';

DateTime at(int h, int m) => DateTime(2026, 11, 29, h, m);

void main() {
  group('greetingFor', () {
    test('sınırlar', () {
      expect(greetingFor(at(4, 59)), 'İyi akşamlar');
      expect(greetingFor(at(5, 0)), 'Günaydın');
      expect(greetingFor(at(11, 59)), 'Günaydın');
      expect(greetingFor(at(12, 0)), 'İyi günler');
      expect(greetingFor(at(17, 59)), 'İyi günler');
      expect(greetingFor(at(18, 0)), 'İyi akşamlar');
    });

    test('gece yarısı', () {
      expect(greetingFor(at(0, 0)), 'İyi akşamlar');
      expect(greetingFor(at(23, 59)), 'İyi akşamlar');
    });
  });

  test('relativeDayLabel', () {
    expect(relativeDayLabel(0), 'Bugün');
    expect(relativeDayLabel(1), 'Yarın');
    expect(relativeDayLabel(4), '4 gün sonra');
    expect(relativeDayLabel(-1), '');
  });

  test('initialOf: Türkçe büyük harf', () {
    expect(initialOf('ayşe'), 'A');
    expect(initialOf('  ilke'), 'İ');
    expect(initialOf('ışıl'), 'I');
    expect(initialOf(null), '');
    expect(initialOf('  '), '');
  });
}
