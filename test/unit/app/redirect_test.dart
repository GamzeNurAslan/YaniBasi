import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/app/redirect.dart';
import 'package:yanibasi_app/core/supabase/supabase_providers.dart';

String? r(String location, SessionStatus s) =>
    redirectFor(location: location, session: s);

void main() {
  group('loading', () {
    test('herhangi bir konumdan /acilis', () {
      expect(r('/ana-sayfa', SessionStatus.loading), '/acilis');
      expect(r('/giris', SessionStatus.loading), '/acilis');
    });
    test('/acilis içinde kalır', () {
      expect(r('/acilis', SessionStatus.loading), isNull);
    });
  });

  group('signedOut', () {
    test('korunan konumlar /giris', () {
      for (final l in ['/ana-sayfa', '/takip', '/randevular', '/profil']) {
        expect(r(l, SessionStatus.signedOut), '/giris', reason: l);
      }
    });
    test('auth konumları olduğu gibi', () {
      for (final l in ['/giris', '/kayit', '/sifre-sifirla']) {
        expect(r(l, SessionStatus.signedOut), isNull, reason: l);
      }
    });
    test('/acilis de /giris e gider', () {
      expect(r('/acilis', SessionStatus.signedOut), '/giris');
    });
  });

  group('signedIn', () {
    test('/sifre-sifirla konumunda kalır', () {
      expect(r('/sifre-sifirla', SessionStatus.signedIn), isNull);
    });
    test('/acilis /giris /kayit → /ana-sayfa', () {
      for (final l in ['/acilis', '/giris', '/kayit']) {
        expect(r(l, SessionStatus.signedIn), '/ana-sayfa', reason: l);
      }
    });
    test('diğer konumlar olduğu gibi', () {
      for (final l in ['/ana-sayfa', '/takip', '/profil']) {
        expect(r(l, SessionStatus.signedIn), isNull, reason: l);
      }
    });
  });
}
