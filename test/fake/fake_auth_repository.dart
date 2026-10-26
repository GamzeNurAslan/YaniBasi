import 'dart:async';

import 'package:yanibasi_app/features/auth/data/auth_repository.dart';

class FakeAuthRepository implements AuthRepository {
  int signInCalls = 0;
  int signUpCalls = 0;
  int signOutCalls = 0;
  int sendCodeCalls = 0;
  int verifyCodeCalls = 0;
  int updatePasswordCalls = 0;


  @override
  String? currentEmail = 'ayse.demo@example.com';

  Object? errorToThrow;
  Completer<void>? gate;

  String? lastEmail;
  String? lastPassword;
  String? lastDisplayName;
  String? lastCode;
  String? lastNewPassword;

  Future<void> _run() async {
    final bekle = gate;
    if (bekle != null) await bekle.future;
    final hata = errorToThrow;
    if (hata != null) throw hata;
  }

  @override
  Future<void> signIn({required String email, required String password}) async {
    signInCalls++;
    lastEmail = email;
    lastPassword = password;
    await _run();
  }

  @override
  Future<void> signUp({
    required String email,
    required String password,
    required String displayName,
  }) async {
    signUpCalls++;
    lastEmail = email;
    lastPassword = password;
    lastDisplayName = displayName;
    await _run();
  }

  @override
  Future<void> signOut() async {
    signOutCalls++;
    await _run();
  }

  @override
  Future<void> sendPasswordResetCode(String email) async {
    sendCodeCalls++;
    lastEmail = email;
    await _run();
  }

  @override
  Future<void> verifyPasswordResetCode({
    required String email,
    required String code,
  }) async {
    verifyCodeCalls++;
    lastEmail = email;
    lastCode = code;
    await _run();
  }

  @override
  Future<void> updatePassword(String newPassword) async {
    updatePasswordCalls++;
    lastNewPassword = newPassword;
    await _run();
  }
}
