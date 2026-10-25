import 'package:flutter_test/flutter_test.dart';

import 'package:yanibasi_app/core/config/app_config.dart';

void main() {
  group('AppConfig', () {
    test('boş URL hatası verir', () {
      expect(
        () => AppConfig.validate(url: '', publishableKey: 'test-key'),
        throwsA(
          isA<AppConfigException>().having(
            (error) => error.problems,
            'problems',
            contains('SUPABASE_URL eksik'),
          ),
        ),
      );
    });

    test('boş anahtar hatası verir', () {
      expect(
        () => AppConfig.validate(
          url: 'https://example.supabase.co',
          publishableKey: '',
        ),
        throwsA(
          isA<AppConfigException>().having(
            (error) => error.problems,
            'problems',
            contains('SUPABASE_PUBLISHABLE_KEY eksik'),
          ),
        ),
      );
    });

    test('ikisi de boşsa iki sorun döndürür', () {
      try {
        AppConfig.validate(url: '', publishableKey: '');
        fail('AppConfigException bekleniyordu.');
      } on AppConfigException catch (error) {
        expect(error.problems, hasLength(2));
      }
    });

    test('geçersiz URL hatası verir', () {
      expect(
        () => AppConfig.validate(url: 'abc', publishableKey: 'test-key'),
        throwsA(
          isA<AppConfigException>().having(
            (error) => error.problems,
            'problems',
            contains('SUPABASE_URL geçerli bir adres değil'),
          ),
        ),
      );
    });

    test('geçerli değerleri kabul eder', () {
      final config = AppConfig.validate(
        url: ' http://10.0.2.2:54321 ',
        publishableKey: ' test-key ',
      );

      expect(config.supabaseUrl, 'http://10.0.2.2:54321');
      expect(config.supabasePublishableKey, 'test-key');
    });

    test('hata mesajında gizli değerleri göstermez', () {
      const secret = 'my-secret-url';

      try {
        AppConfig.validate(url: secret, publishableKey: '');
        fail('AppConfigException bekleniyordu.');
      } on AppConfigException catch (error) {
        expect(error.problems.join(' '), isNot(contains(secret)));
      }
    });
  });
}
