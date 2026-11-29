import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/features/profile/domain/mask_email.dart';

void main() {
  test('YT9: ilk iki karakter + ••••• + @alan', () {
    expect(maskEmail('ayse.demo@example.com'), 'ay•••••@example.com');
  });

  test('kısa yerel kısım: tek karakter görünür', () {
    expect(maskEmail('ab@test.com'), 'a•••••@test.com');
    expect(maskEmail('a@test.com'), 'a•••••@test.com');
  });

  test('@ yoksa ya da başta ise adres sızmaz', () {
    expect(maskEmail('adres'), '•••••');
    expect(maskEmail('@test.com'), '•••••');
  });
}
