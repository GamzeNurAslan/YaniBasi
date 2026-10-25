import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:yanibasi_app/core/errors/app_failure.dart';
import 'package:yanibasi_app/features/auth/data/auth_error_mapper.dart';

void main() {
  const beklenenMesajlar = <String, String>{
    'invalid_credentials': 'E-posta veya şifre hatalı.',
    'user_already_exists': 'Bu e-posta ile zaten bir hesap var.',
    'email_exists': 'Bu e-posta ile zaten bir hesap var.',
    'weak_password': 'Şifre en az 8 karakter olmalı.',
    'over_email_send_rate_limit':
        'Çok fazla deneme yapıldı. Biraz bekleyip tekrar dene.',
    'over_request_rate_limit':
        'Çok fazla deneme yapıldı. Biraz bekleyip tekrar dene.',
    'otp_expired': 'Kod hatalı ya da süresi dolmuş. Yeni kod iste.',
    'same_password': 'Yeni şifre eskisinden farklı olmalı.',
    'email_address_invalid': 'Geçerli bir e-posta adresi gir.',
    'validation_failed': 'Geçerli bir e-posta adresi gir.',
  };

  group('mapAuthException', () {
    beklenenMesajlar.forEach((kod, mesaj) {
      test('$kod → AuthFailure ve doğru mesaj', () {
        final failure = mapAuthException(
          AuthException('sunucudan gelen ham mesaj', code: kod),
        );

        expect(failure, isA<AuthFailure>());
        expect(failure.userMessage, mesaj);
      });
    });

    test('bilinmeyen kod → varsayılan AuthFailure', () {
      final failure = mapAuthException(
        AuthException('ham mesaj', code: 'baska_bir_kod'),
      );

      expect(failure, isA<AuthFailure>());
      expect(failure.userMessage, const AuthFailure().userMessage);
    });

    test('kodsuz hata → varsayılan AuthFailure', () {
      final failure = mapAuthException(AuthException('ham mesaj'));

      expect(failure, isA<AuthFailure>());
      expect(failure.userMessage, const AuthFailure().userMessage);
    });

    test('AuthRetryableFetchException → NetworkFailure', () {
      final failure = mapAuthException(AuthRetryableFetchException());

      expect(failure, isA<NetworkFailure>());
    });

    test('sunucunun ham mesajı kullanıcıya gösterilmez', () {
      final failure = mapAuthException(
        AuthException('gizli sunucu detayı', code: 'invalid_credentials'),
      );

      expect(failure.userMessage, isNot(contains('gizli')));
    });
  });
}
