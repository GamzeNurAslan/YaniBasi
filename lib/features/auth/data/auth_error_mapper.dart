import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/app_failure.dart';

/// Supabase Auth hatalarını kullanıcıya gösterilecek güvenli mesajlara çevirir.
/// Sunucudan gelen e.message kullanıcıya hiçbir zaman gösterilmez.
AppFailure mapAuthException(AuthException e) {
  if (e is AuthRetryableFetchException) {
    return const NetworkFailure();
  }

  switch (e.code) {
    case 'invalid_credentials':
      return const AuthFailure('E-posta veya şifre hatalı.');
    case 'user_already_exists':
    case 'email_exists':
      return const AuthFailure('Bu e-posta ile zaten bir hesap var.');
    case 'weak_password':
      return const AuthFailure('Şifre en az 8 karakter olmalı.');
    case 'over_email_send_rate_limit':
    case 'over_request_rate_limit':
      return const AuthFailure(
        'Çok fazla deneme yapıldı. Biraz bekleyip tekrar dene.',
      );
    case 'otp_expired':
      return const AuthFailure(
        'Kod hatalı ya da süresi dolmuş. Yeni kod iste.',
      );
    case 'same_password':
      return const AuthFailure('Yeni şifre eskisinden farklı olmalı.');
    case 'email_address_invalid':
    case 'validation_failed':
      return const AuthFailure('Geçerli bir e-posta adresi gir.');
    default:
      return const AuthFailure();
  }
}
