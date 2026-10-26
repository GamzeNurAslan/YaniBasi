import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/supabase/supabase_providers.dart';
import 'auth_error_mapper.dart';

class AuthRepository {
  AuthRepository(this._auth);
  final GoTrueClient _auth;

  String? get currentEmail => _auth.currentUser?.email;

  Future<void> signUp({
    required String email,
    required String password,
    required String displayName,
  }) => guardSupabase(() async {
    try {
      await _auth.signUp(
        email: email.trim(),
        password: password,
        data: {'display_name': displayName.trim()},
      );
    } on AuthException catch (e) {
      throw mapAuthException(e);
    }
  });

  Future<void> signIn({required String email, required String password}) =>
      guardSupabase(() async {
        try {
          await _auth.signInWithPassword(
            email: email.trim(),
            password: password,
          );
        } on AuthException catch (e) {
          throw mapAuthException(e);
        }
      });

  Future<void> signOut() => guardSupabase(() async {
    try {
      await _auth.signOut();
    } on AuthException catch (e) {
      throw mapAuthException(e);
    }
  });

  Future<void> sendPasswordResetCode(String email) => guardSupabase(() async {
    try {
      await _auth.resetPasswordForEmail(email.trim());
    } on AuthException catch (e) {
      throw mapAuthException(e);
    }
  });

  Future<void> verifyPasswordResetCode({
    required String email,
    required String code,
  }) => guardSupabase(() async {
    try {
      await _auth.verifyOTP(
        email: email.trim(),
        token: code.trim(),
        type: OtpType.recovery,
      );
    } on AuthException catch (e) {
      throw mapAuthException(e);
    }
  });

  Future<void> updatePassword(String newPassword) => guardSupabase(() async {
    try {
      await _auth.updateUser(UserAttributes(password: newPassword));
    } on AuthException catch (e) {
      throw mapAuthException(e);
    }
  });
}

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(ref.watch(supabaseClientProvider).auth),
);
