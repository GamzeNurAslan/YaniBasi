// #130: Supabase veri ayarı, bu bilgisayardaki gerçek soketlerle. İstek dışarı
// çıkmaz: yalnızca 127.0.0.1 kullanılır.
//
// supabase 2.16.5'te `client.from()` bu ayarı sorguya aktarmıyor (yeniden
// deneme ve zaman aşımı yok sayılıyor); `client.rest.from()` aktarıyor. Bu
// yüzden repository'ler `rest.from` kullanır.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:yanibasi_app/app/bootstrap.dart';
import 'package:yanibasi_app/core/errors/app_failure.dart';
import 'package:yanibasi_app/features/symptoms/data/symptom_repository.dart';

/// Bir okuma isteğinin hatayla bitmesi ne kadar sürüyor?
Future<(Object?, Duration)> timeRead(
  String url,
  PostgrestClientOptions o,
) async {
  final client = SupabaseClient(
    url,
    'test-anahtari',
    postgrestOptions: o,
    authOptions: const AuthClientOptions(autoRefreshToken: false),
  );
  final watch = Stopwatch()..start();
  Object? error;
  try {
    await SymptomRepository(client).list();
  } catch (e) {
    error = e;
  }
  await client.dispose();
  return (error, watch.elapsed);
}

void main() {
  // Widget testleri ağı engeller; bu dosyada gerçek soket gerekiyor.
  setUpAll(() => HttpOverrides.global = null);

  test('repository dosyaları ayarı yok sayan client.from() kullanmaz', () {
    final bad = <String>[];
    for (final f in Directory('lib/features').listSync(recursive: true)) {
      if (f is! File || !f.path.endsWith('.dart')) continue;
      if (RegExp(r'_client\s*\.from\(').hasMatch(f.readAsStringSync())) {
        bad.add(f.path);
      }
    }
    expect(bad, isEmpty, reason: '_client.rest.from(...) kullan');
  });

  test('ayar: yeniden deneme kapalı, deneme başına 10 sn', () {
    expect(postgrestOptions.retryEnabled, isFalse);
    expect(postgrestOptions.requestTimeout, const Duration(seconds: 10));
  });

  test(
    'bağlantı reddedilince: varsayılan en az 7 sn, yeni ayar daha kısa',
    () async {
      // Dinlenmeyen bir yerel port.
      final probe = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
      final url = 'http://127.0.0.1:${probe.port}';
      await probe.close();

      final (oldError, oldTime) = await timeRead(
        url,
        const PostgrestClientOptions(),
      );
      final (newError, newTime) = await timeRead(url, postgrestOptions);

      expect(oldError, isA<NetworkFailure>());
      expect(newError, isA<NetworkFailure>());
      expect(oldTime, greaterThanOrEqualTo(const Duration(seconds: 7)));
      // Windows "bağlantı reddedildi"yi ~2 sn'de bildirir; telefonda hemen.
      expect(newTime, lessThan(const Duration(seconds: 5)));
    },
    timeout: const Timeout(Duration(minutes: 1)),
  );

  test('bağlantı kurulup yanıt gelmezse 10 sn sonra ağ hatası', () async {
    final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    final sockets = <Socket>[];
    server.listen(sockets.add); // kabul eder, hiç yanıt vermez
    addTearDown(() async {
      for (final s in sockets) {
        s.destroy();
      }
      await server.close();
    });

    final (error, time) = await timeRead(
      'http://127.0.0.1:${server.port}',
      postgrestOptions,
    );

    expect(error, isA<NetworkFailure>());
    expect(time, greaterThanOrEqualTo(const Duration(seconds: 9)));
    expect(time, lessThan(const Duration(seconds: 15)));
  }, timeout: const Timeout(Duration(minutes: 1)));
}
