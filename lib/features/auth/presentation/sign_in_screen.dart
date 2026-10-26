import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/app_failure.dart';
import 'auth_controller.dart';
import 'sign_in_view.dart';

class SignInScreen extends ConsumerWidget {
  const SignInScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);

    return Scaffold(
      body: SignInView(
        isSubmitting: auth.isLoading,
        errorMessage: auth.hasError ? userMessageOf(auth.error!) : null,
        onSubmit: (email, password) async {
          await ref
              .read(authControllerProvider.notifier)
              .signIn(email: email, password: password);
          if (!context.mounted) return;
          if (!ref.read(authControllerProvider).hasError) {
            context.go('/ana-sayfa');
          }
        },
        onGoToSignUp: () => context.go('/kayit'),
        onForgotPassword: () => context.go('/sifre-sifirla'),
      ),
    );
  }
}
