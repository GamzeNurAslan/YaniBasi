import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/app/redirect.dart';
import 'package:yanibasi_app/core/supabase/supabase_providers.dart';

String? r(
  String location,
  SessionStatus s, [
  ConsentGate c = ConsentGate.given,
]) => redirectFor(location: location, session: s, consent: c);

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
    test('/riza da oturumsuz /giris e gider', () {
      expect(
        r('/riza', SessionStatus.signedOut, ConsentGate.missing),
        '/giris',
      );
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

  group('signedIn, rıza verilmiş', () {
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
    test('kural 4: rıza var ve konum /riza → /ana-sayfa', () {
      expect(r('/riza', SessionStatus.signedIn), '/ana-sayfa');
    });
  });

  group('kural 4: rıza', () {
    test('rıza yok, korunan konum → /riza', () {
      for (final l in [
        '/ana-sayfa',
        '/takip',
        '/profil',
        '/giris',
        '/acilis',
      ]) {
        expect(
          r(l, SessionStatus.signedIn, ConsentGate.missing),
          '/riza',
          reason: l,
        );
      }
    });
    test('rıza yok, konum /riza → olduğu yerde', () {
      expect(r('/riza', SessionStatus.signedIn, ConsentGate.missing), isNull);
    });
    test('rıza yok ama /sifre-sifirla → olduğu yerde', () {
      expect(
        r('/sifre-sifirla', SessionStatus.signedIn, ConsentGate.missing),
        isNull,
      );
    });
    test('rıza durumu yükleniyor → /acilis', () {
      expect(
        r('/ana-sayfa', SessionStatus.signedIn, ConsentGate.loading),
        '/acilis',
      );
      expect(r('/acilis', SessionStatus.signedIn, ConsentGate.loading), isNull);
    });
    test('oturum yokken rıza durumu önemsiz', () {
      expect(r('/giris', SessionStatus.signedOut, ConsentGate.missing), isNull);
    });
  });
}
