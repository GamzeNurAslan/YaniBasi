import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:yanibasi_app/core/errors/app_failure.dart';

void main() {
  test('Postgrest hata kodlarını doğru türe çevirir', () async {
    final cases = <String, Type>{
      '42501': UnauthorizedFailure,
      '23505': ConflictFailure,
      '23503': ValidationFailure,
      '23514': ValidationFailure,
      '23502': ValidationFailure,
      '22P02': ValidationFailure,
      '99999': UnknownFailure,
    };

    for (final entry in cases.entries) {
      final future = guardSupabase<void>(() async {
        throw PostgrestException(message: 'test', code: entry.key);
      });

      await expectLater(
        future,
        throwsA(predicate((error) => error.runtimeType == entry.value)),
      );
    }
  });

  test('SocketException ağ hatasına dönüşür', () async {
    final future = guardSupabase<void>(() async {
      throw const SocketException('network');
    });

    await expectLater(future, throwsA(isA<NetworkFailure>()));
  });

  test('AppFailure tekrar dönüştürülmez', () async {
    final future = guardSupabase<void>(() async {
      throw const ConflictFailure();
    });

    await expectLater(future, throwsA(isA<ConflictFailure>()));
  });

  test('bilinmeyen hata mesajı gizli metni içermez', () {
    final message = userMessageOf(Exception('gizli bilgi'));

    expect(message, isNot(contains('gizli bilgi')));
  });
}
