import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/app/redirect.dart';
import 'package:yanibasi_app/core/supabase/supabase_providers.dart';

String? r(
  String location,
  SessionStatus session, [
  ConsentGate consent = ConsentGate.given,
  PregnancyGate pregnancy = PregnancyGate.active,
]) {
  return redirectFor(
    location: location,
    session: session,
    consent: consent,
    pregnancy: pregnancy,
  );
}

void main() {
  group('loading', () {
    test('ana sayfadaysa açılışa yönlendirir', () {
      expect(r('/ana-sayfa', SessionStatus.loading), '/acilis');
    });

    test('açılıştaysa yönlendirme yapmaz', () {
      expect(r('/acilis', SessionStatus.loading), isNull);
    });

    test('giriş ekranından açılışa yönlendirir', () {
      expect(r('/giris', SessionStatus.loading), '/acilis');
    });
  });

  group('signedOut', () {
    test('ana sayfadaysa girişe yönlendirir', () {
      expect(r('/ana-sayfa', SessionStatus.signedOut), '/giris');
    });

    test('korunan konumları girişe yönlendirir', () {
      for (final location in ['/takip', '/araclar', '/randevular', '/profil']) {
        expect(
          r(location, SessionStatus.signedOut),
          '/giris',
          reason: location,
        );
      }
    });

    test('giriş ekranında kalır', () {
      expect(r('/giris', SessionStatus.signedOut), isNull);
    });

    test('kayıt ekranında kalır', () {
      expect(r('/kayit', SessionStatus.signedOut), isNull);
    });

    test('şifre sıfırlama ekranında kalır', () {
      expect(r('/sifre-sifirla', SessionStatus.signedOut), isNull);
    });

    test('rıza ekranından girişe yönlendirir', () {
      expect(
        r('/riza', SessionStatus.signedOut, ConsentGate.missing),
        '/giris',
      );
    });

    test('açılıştan girişe yönlendirir', () {
      expect(r('/acilis', SessionStatus.signedOut), '/giris');
    });
  });

  group('signedIn', () {
    test('şifre sıfırlama ekranında kalır', () {
      expect(r('/sifre-sifirla', SessionStatus.signedIn), isNull);
    });

    test('girişten ana sayfaya yönlendirir', () {
      expect(r('/giris', SessionStatus.signedIn), '/ana-sayfa');
    });

    test('kayıt ekranından ana sayfaya yönlendirir', () {
      expect(r('/kayit', SessionStatus.signedIn), '/ana-sayfa');
    });

    test('açılıştan ana sayfaya yönlendirir', () {
      expect(r('/acilis', SessionStatus.signedIn), '/ana-sayfa');
    });

    test('ana sayfada kalır', () {
      expect(r('/ana-sayfa', SessionStatus.signedIn), isNull);
    });

    test('diğer korunan konumlarda kalır', () {
      for (final location in ['/takip', '/araclar', '/randevular', '/profil']) {
        expect(r(location, SessionStatus.signedIn), isNull, reason: location);
      }
    });

    test('rıza verilmişse rıza ekranından ana sayfaya gider', () {
      expect(r('/riza', SessionStatus.signedIn), '/ana-sayfa');
    });
  });

  group('rıza kontrolü', () {
    test('rıza yoksa korunan konumdan rıza ekranına gider', () {
      for (final location in [
        '/ana-sayfa',
        '/takip',
        '/profil',
        '/giris',
        '/acilis',
      ]) {
        expect(
          r(location, SessionStatus.signedIn, ConsentGate.missing),
          '/riza',
          reason: location,
        );
      }
    });

    test('rıza yoksa rıza ekranında kalır', () {
      expect(r('/riza', SessionStatus.signedIn, ConsentGate.missing), isNull);
    });

    test('rıza yokken şifre sıfırlama ekranında kalır', () {
      expect(
        r('/sifre-sifirla', SessionStatus.signedIn, ConsentGate.missing),
        isNull,
      );
    });

    test('rıza durumu yükleniyorsa açılışa gider', () {
      expect(
        r('/ana-sayfa', SessionStatus.signedIn, ConsentGate.loading),
        '/acilis',
      );
      expect(r('/acilis', SessionStatus.signedIn, ConsentGate.loading), isNull);
    });

    test('oturum yokken rıza durumu önemsenmez', () {
      expect(r('/giris', SessionStatus.signedOut, ConsentGate.missing), isNull);
    });
  });

  group('yükleme hatası (#178)', () {
    test('rıza okunamadıysa rıza ekranına değil açılışa gider', () {
      for (final location in ['/ana-sayfa', '/riza', '/baslangic']) {
        expect(
          r(location, SessionStatus.signedIn, ConsentGate.error),
          '/acilis',
          reason: location,
        );
      }
      expect(r('/acilis', SessionStatus.signedIn, ConsentGate.error), isNull);
      expect(
        r('/sifre-sifirla', SessionStatus.signedIn, ConsentGate.error),
        isNull,
      );
    });

    test('gebelik okunamadıysa başlangıca değil açılışa gider', () {
      String? p(String location) => r(
        location,
        SessionStatus.signedIn,
        ConsentGate.given,
        PregnancyGate.error,
      );
      expect(p('/ana-sayfa'), '/acilis');
      expect(p('/baslangic'), '/acilis');
      expect(p('/acilis'), isNull);
    });

    test('oturum yokken hata önemsenmez', () {
      expect(
        r('/acilis', SessionStatus.signedOut, ConsentGate.error),
        '/giris',
      );
    });
  });

  group('gebelik kontrolü', () {
    String? p(String location, PregnancyGate gate) =>
        r(location, SessionStatus.signedIn, ConsentGate.given, gate);

    test('gebelik yoksa korunan konumdan başlangıca gider', () {
      for (final location in [
        '/ana-sayfa',
        '/takip',
        '/profil',
        '/riza',
        '/giris',
        '/acilis',
      ]) {
        expect(p(location, PregnancyGate.none), '/baslangic', reason: location);
      }
    });

    test('gebelik yoksa başlangıçta kalır', () {
      expect(p('/baslangic', PregnancyGate.none), isNull);
    });

    test('gebelik yüklenirken açılışa gider, açılıştaysa kalır', () {
      expect(p('/ana-sayfa', PregnancyGate.loading), '/acilis');
      expect(p('/baslangic', PregnancyGate.loading), '/acilis');
      expect(p('/acilis', PregnancyGate.loading), isNull);
    });

    test('aktif gebelik varken başlangıçtan ana sayfaya gider', () {
      expect(p('/baslangic', PregnancyGate.active), '/ana-sayfa');
    });

    test('aktif gebelik varken açılıştan ana sayfaya gider', () {
      expect(p('/acilis', PregnancyGate.active), '/ana-sayfa');
    });

    test('aktif gebelik varken korunan konumlarda kalır', () {
      for (final location in [
        '/ana-sayfa',
        '/takip',
        '/araclar',
        '/araclar/kasilma',
        '/profil/gebelik',
      ]) {
        expect(p(location, PregnancyGate.active), isNull, reason: location);
      }
    });

    test('rıza yokken gebelik durumu önemsenmez', () {
      expect(
        r(
          '/ana-sayfa',
          SessionStatus.signedIn,
          ConsentGate.missing,
          PregnancyGate.none,
        ),
        '/riza',
      );
    });

    test('şifre sıfırlama ve oturumsuz durumda gebelik önemsenmez', () {
      expect(
        r(
          '/sifre-sifirla',
          SessionStatus.signedIn,
          ConsentGate.given,
          PregnancyGate.none,
        ),
        isNull,
      );
      expect(
        r(
          '/giris',
          SessionStatus.signedOut,
          ConsentGate.given,
          PregnancyGate.none,
        ),
        isNull,
      );
    });
  });
}
