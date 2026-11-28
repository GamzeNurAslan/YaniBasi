// BT7.H1: Health Connect kaydını ekleme. Gerçek Supabase istemcisi,
// 127.0.0.1'de PostgREST gibi yanıt veren küçük bir sunucuya istek atar;
// istek dışarı çıkmaz.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:yanibasi_app/app/bootstrap.dart';
import 'package:yanibasi_app/core/errors/app_failure.dart';
import 'package:yanibasi_app/features/measurements/data/measurement_repository.dart';
import 'package:yanibasi_app/features/measurements/domain/measurement_input.dart';
import 'package:yanibasi_app/features/measurements/domain/measurement_type.dart';

final _input = MeasurementInput(
  type: MeasurementType.weight,
  measuredAt: DateTime.utc(2026, 11, 20, 7),
  weightKg: 61.2,
);

/// Her isteğe [status] ve [body] ile yanıt veren sunucu; gelen gövdeyi saklar.
Future<(HttpServer, List<Object?>)> _server(int status, String body) async {
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
  final received = <Object?>[];
  server.listen((request) async {
    final text = await utf8.decoder.bind(request).join();
    received.add(text.isEmpty ? null : jsonDecode(text));
    request.response
      ..statusCode = status
      ..headers.contentType = ContentType.json
      ..write(body);
    await request.response.close();
  });
  return (server, received);
}

Future<bool> _import(HttpServer server) async {
  final client = SupabaseClient(
    'http://127.0.0.1:${server.port}',
    'test-anahtari',
    postgrestOptions: postgrestOptions,
    authOptions: const AuthClientOptions(autoRefreshToken: false),
  );
  addTearDown(client.dispose);
  return MeasurementRepository(client).importFromHealthConnect(
    pregnancyId: 'p1',
    input: _input,
    externalId: 'hc-1',
  );
}

String _error(String code) =>
    jsonEncode({'code': code, 'message': 'x', 'details': null, 'hint': null});

void main() {
  setUpAll(() => HttpOverrides.global = null);

  test(
    'eklenince true; kaynak ve kayıt kimliği gönderiliyor, user_id yok',
    () async {
      final (server, received) = await _server(201, '');
      addTearDown(server.close);

      expect(await _import(server), isTrue);

      final body = received.single;
      final row = (body is List ? body.single : body) as Map<String, dynamic>;
      expect(row['source'], 'health_connect');
      expect(row['external_id'], 'hc-1');
      expect(row['pregnancy_id'], 'p1');
      expect(row['type'], 'weight');
      expect(row['weight_kg'], 61.2);
      expect(row.containsKey('user_id'), isFalse);
    },
  );

  test('aynı kayıt zaten varsa (23505) false, hata fırlatmaz', () async {
    final (server, _) = await _server(409, _error('23505'));
    addTearDown(server.close);

    expect(await _import(server), isFalse);
  });

  test('başka bir hata yutulmaz (yetki: 42501)', () async {
    final (server, _) = await _server(403, _error('42501'));
    addTearDown(server.close);

    await expectLater(_import(server), throwsA(isA<UnauthorizedFailure>()));
  });

  test('düzenleme gövdesi kaynağı değiştirmez: source ve external_id yok', () {
    final json = MeasurementRepository.toWriteJson(_input);
    expect(json.containsKey('source'), isFalse);
    expect(json.containsKey('external_id'), isFalse);
  });
}
