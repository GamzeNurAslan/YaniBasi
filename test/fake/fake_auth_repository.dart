

import 'package:yanibasi_app/features/auth/data/auth_repository.dart';

class FakeAuthRepository implements AuthRepository {
  int signInCalls = 0;
  int signUpCalls = 0;
  int signOutCalls = 0;
  Object? errorToThrow;

  @override
  Future<void> signIn({required String email, required String password}) async {
    signInCalls++;
    if (errorToThrow != null) throw errorToThrow!;
  }

  @override
  Future<void> signUp({
    required String email,
    required String password,
    required String displayName,
  }) async {
    signUpCalls++;
    if (errorToThrow != null) throw errorToThrow!;
  }

  @override
  Future<void> signOut() async {
    signOutCalls++;
    if (errorToThrow != null) throw errorToThrow!;
  }

  @override
  Future<void> sendPasswordResetCode(String email) async {
    if (errorToThrow != null) throw errorToThrow!;
  }

  @override
  Future<void> verifyPasswordResetCode({
    required String email,
    required String code,
  }) async {
    if (errorToThrow != null) throw errorToThrow!;
  }

  @override
  Future<void> updatePassword(String newPassword) async {
    if (errorToThrow != null) throw errorToThrow!;
  }
}