import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/features/auth/domain/auth_validators.dart';

void main() {
  group('emailError', () {
    test('boş', () => expect(emailError(' '), 'E-posta adresini yaz.'));
    test('null', () => expect(emailError(null), 'E-posta adresini yaz.'));
    test(
      'geçersiz',
      () => expect(emailError('ayse'), 'Geçerli bir e-posta adresi gir.'),
    );
    test('geçerli', () => expect(emailError('a@test.com'), isNull));
  });

  group('passwordError', () {
    test('kısa', () {
      expect(passwordError('1234567'), 'Şifre en az 8 karakter olmalı.');
    });
    test('null', () => expect(passwordError(null), isNotNull));
    test('geçerli', () => expect(passwordError('12345678'), isNull));
  });

  group('passwordConfirmError', () {
    test('farklı', () {
      expect(
        passwordConfirmError('12345678', '1234567x'),
        'Şifreler aynı değil.',
      );
    });
    test(
      'aynı',
      () => expect(passwordConfirmError('12345678', '12345678'), isNull),
    );
  });

  group('displayNameError', () {
    test('boş', () => expect(displayNameError('  '), 'Adını yaz.'));
    test('uzun', () {
      expect(displayNameError('a' * 51), 'Ad en fazla 50 karakter olabilir.');
    });
    test(
      'trim sonrası 50',
      () => expect(displayNameError(' ${'a' * 50} '), isNull),
    );
    test('geçerli', () => expect(displayNameError('Ayşe'), isNull));
  });
}
