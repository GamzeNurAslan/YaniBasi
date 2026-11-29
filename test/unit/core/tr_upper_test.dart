import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/core/widgets/eyebrow.dart';

void main() {
  test('trUpper Türkçe büyük harf kurallarını uygular', () {
    expect(trUpper('pazar, 29 kasım'), 'PAZAR, 29 KASIM');
    expect(trUpper('bilgi'), 'BİLGİ');
    expect(trUpper('ışık'), 'IŞIK');
    expect(trUpper('ĞÜŞİÖÇ ğüşıöç'), 'ĞÜŞİÖÇ ĞÜŞIÖÇ');
  });
}
