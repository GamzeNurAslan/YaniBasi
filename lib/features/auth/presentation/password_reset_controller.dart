import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_failure.dart';
import '../data/auth_repository.dart';

enum PasswordResetStep { enterEmail, enterCode, done }

class PasswordResetState {
  final PasswordResetStep step;
  final String email;
  final bool isSubmitting;
  final String? errorMessage;
  final String? infoMessage;

  const PasswordResetState({
    this.step = PasswordResetStep.enterEmail,
    this.email = '',
    this.isSubmitting = false,
    this.errorMessage,
    this.infoMessage,
  });

  PasswordResetState copyWith({
    PasswordResetStep? step,
    String? email,
    bool? isSubmitting,
    String? errorMessage,
    String? infoMessage,
  }) {
    return PasswordResetState(
      step: step ?? this.step,
      email: email ?? this.email,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: errorMessage,
      infoMessage: infoMessage,
    );
  }
}

class PasswordResetController extends Notifier<PasswordResetState> {
  @override
  PasswordResetState build() => const PasswordResetState();

  Future<void> sendCode(String email) async {
    state = state.copyWith(isSubmitting: true, errorMessage: null);
    try {
      await ref.read(authRepositoryProvider).sendPasswordResetCode(email);
      state = state.copyWith(
        step: PasswordResetStep.enterCode,
        email: email,
        isSubmitting: false,
        infoMessage: 'E-posta adresin kayıtlıysa 6 haneli bir kod gönderdik.',
      );
    } catch (e) {
      state = state.copyWith(
        isSubmitting: false,
        errorMessage: userMessageOf(e),
      );
    }
  }

  Future<void> resendCode() async {
    if (state.email.isEmpty) return;
    await sendCode(state.email);
  }

  Future<void> confirm({
    required String code,
    required String newPassword,
  }) async {
    state = state.copyWith(isSubmitting: true, errorMessage: null);
    try {
      final repo = ref.read(authRepositoryProvider);
      await repo.verifyPasswordResetCode(email: state.email, code: code);
      await repo.updatePassword(newPassword);
      state = state.copyWith(step: PasswordResetStep.done, isSubmitting: false);
    } catch (e) {
      state = state.copyWith(
        isSubmitting: false,
        errorMessage: userMessageOf(e),
      );
    }
  }

  void reset() {
    state = const PasswordResetState();
  }
}

final passwordResetControllerProvider =
    NotifierProvider<PasswordResetController, PasswordResetState>(
      PasswordResetController.new,
    );
