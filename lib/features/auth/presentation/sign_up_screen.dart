import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/app_failure.dart';
import 'auth_controller.dart';
import 'sign_up_view.dart';

class SignUpScreen extends ConsumerWidget {
  const SignUpScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);

    return Scaffold(
      body: SignUpView(
        isSubmitting: auth.isLoading,
        errorMessage: auth.hasError ? userMessageOf(auth.error!) : null,
        onSubmit: (displayName, email, password) async {
          await ref
              .read(authControllerProvider.notifier)
              .signUp(
                email: email,
                password: password,
                displayName: displayName,
              );
          if (!context.mounted) return;
          if (!ref.read(authControllerProvider).hasError) {
            context.go('/ana-sayfa');
          }
        },
        onGoToSignIn: () => context.go('/giris'),
      ),
    );
  }
}
