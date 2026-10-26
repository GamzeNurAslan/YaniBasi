import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'password_reset_controller.dart';
import 'reset_password_view.dart';

class ResetPasswordScreen extends ConsumerWidget {
  const ResetPasswordScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(passwordResetControllerProvider);
    final controller = ref.read(passwordResetControllerProvider.notifier);

    ref.listen(passwordResetControllerProvider, (previous, next) {
      if (next.step == PasswordResetStep.done &&
          previous?.step != PasswordResetStep.done) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Şifren güncellendi.')));
        controller.reset();
        context.go('/ana-sayfa');
      }
    });

    return Scaffold(
      body: ResetPasswordView(
        codeSent: state.step != PasswordResetStep.enterEmail,
        email: state.email,
        isSubmitting: state.isSubmitting,
        errorMessage: state.errorMessage,
        infoMessage: state.infoMessage,
        onSendCode: controller.sendCode,
        onConfirm: (code, newPassword) =>
            controller.confirm(code: code, newPassword: newPassword),
        onResendCode: controller.resendCode,
        onBackToSignIn: () {
          controller.reset();
          context.go('/giris');
        },
      ),
    );
  }
}
