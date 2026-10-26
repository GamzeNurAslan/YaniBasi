import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/app/redirect.dart';
import 'package:yanibasi_app/core/supabase/supabase_providers.dart';

void main() {
  test('loading ana sayfadaysa açılışa yönlendirir', () {
    expect(
      redirectFor(location: '/ana-sayfa', session: SessionStatus.loading),
      '/acilis',
    );
  });

  test('loading açılıştaysa yönlendirme yapmaz', () {
    expect(
      redirectFor(location: '/acilis', session: SessionStatus.loading),
      isNull,
    );
  });

  test('signedOut ana sayfadaysa girişe yönlendirir', () {
    expect(
      redirectFor(location: '/ana-sayfa', session: SessionStatus.signedOut),
      '/giris',
    );
  });

  test('signedOut giriş ekranında kalır', () {
    expect(
      redirectFor(location: '/giris', session: SessionStatus.signedOut),
      isNull,
    );
  });

  test('signedOut kayıt ekranında kalır', () {
    expect(
      redirectFor(location: '/kayit', session: SessionStatus.signedOut),
      isNull,
    );
  });

  test('signedOut şifre sıfırlama ekranında kalır', () {
    expect(
      redirectFor(location: '/sifre-sifirla', session: SessionStatus.signedOut),
      isNull,
    );
  });

  test('signedIn şifre sıfırlama ekranında kalır', () {
    expect(
      redirectFor(location: '/sifre-sifirla', session: SessionStatus.signedIn),
      isNull,
    );
  });

  test('signedIn girişten ana sayfaya yönlendirir', () {
    expect(
      redirectFor(location: '/giris', session: SessionStatus.signedIn),
      '/ana-sayfa',
    );
  });

  test('signedIn kayıt ekranından ana sayfaya yönlendirir', () {
    expect(
      redirectFor(location: '/kayit', session: SessionStatus.signedIn),
      '/ana-sayfa',
    );
  });

  test('signedIn açılıştan ana sayfaya yönlendirir', () {
    expect(
      redirectFor(location: '/acilis', session: SessionStatus.signedIn),
      '/ana-sayfa',
    );
  });

  test('signedIn ana sayfada kalır', () {
    expect(
      redirectFor(location: '/ana-sayfa', session: SessionStatus.signedIn),
      isNull,
    );
  });
}
