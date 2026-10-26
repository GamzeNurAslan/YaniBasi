import 'dart:async';
import 'dart:developer' as developer;
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

sealed class AppFailure implements Exception {
  const AppFailure(this.userMessage);

  final String userMessage;
}

class NetworkFailure extends AppFailure {
  const NetworkFailure([
    super.userMessage =
        'Bağlantı kurulamadı. İnternetini kontrol edip tekrar dene.',
  ]);
}

class UnauthorizedFailure extends AppFailure {
  const UnauthorizedFailure([
    super.userMessage =
        'Bu işlem için yetkin yok. Çıkış yapıp tekrar giriş yapmayı dene.',
  ]);
}

class ConflictFailure extends AppFailure {
  const ConflictFailure([super.userMessage = 'Bu kayıt zaten var.']);
}

class ValidationFailure extends AppFailure {
  const ValidationFailure([
    super.userMessage =
        'Girdiğin bilgiler geçerli değil. Kontrol edip tekrar dene.',
  ]);
}

class AuthFailure extends AppFailure {
  const AuthFailure([
    super.userMessage = 'Giriş işlemi tamamlanamadı. Tekrar dene.',
  ]);
}

class UnknownFailure extends AppFailure {
  const UnknownFailure([
    super.userMessage = 'Bir şeyler ters gitti. Tekrar dene.',
  ]);
}

Future<T> guardSupabase<T>(Future<T> Function() body) async {
  try {
    return await body();
  } on AppFailure {
    rethrow;
  } on PostgrestException catch (error) {
    final failure = switch (error.code) {
      '42501' => const UnauthorizedFailure(),
      '23505' => const ConflictFailure(),
      '23503' || '23514' || '23502' || '22P02' => const ValidationFailure(),
      _ => const UnknownFailure(),
    };

    _logFailure(failure, error.code);
    throw failure;
  } on AuthRetryableFetchException {
    const failure = NetworkFailure();
    _logFailure(failure, null);
    throw failure;
  } on AuthException {
    const failure = AuthFailure();
    _logFailure(failure, null);
    throw failure;
  } on SocketException {
    const failure = NetworkFailure();
    _logFailure(failure, null);
    throw failure;
  } on TimeoutException {
    const failure = NetworkFailure();
    _logFailure(failure, null);
    throw failure;
  } on HandshakeException {
    const failure = NetworkFailure();
    _logFailure(failure, null);
    throw failure;
  } on http.ClientException {
    const failure = NetworkFailure();
    _logFailure(failure, null);
    throw failure;
  } catch (_) {
    const failure = UnknownFailure();
    _logFailure(failure, null);
    throw failure;
  }
}

void _logFailure(AppFailure failure, String? code) {
  if (kDebugMode) {
    developer.log('${failure.runtimeType} code=$code', name: 'yanibasi');
  }
}

String userMessageOf(Object error) {
  if (error is AppFailure) {
    return error.userMessage;
  }

  return const UnknownFailure().userMessage;
}
