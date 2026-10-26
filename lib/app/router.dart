import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/errors/app_failure.dart';
import '../core/supabase/supabase_providers.dart';
import '../core/widgets/app_button.dart';
import '../features/auth/presentation/auth_controller.dart';
import '../features/auth/presentation/password_reset_controller.dart';
import '../features/auth/presentation/reset_password_view.dart';
import '../features/auth/presentation/sign_in_view.dart';
import '../features/auth/presentation/sign_up_view.dart';
import '../features/profile/presentation/profile_view.dart';
import 'app_shell.dart';
import 'placeholder_screen.dart';
import 'redirect.dart';

final initialLocationProvider = Provider<String>((ref) {
  return '/ana-sayfa';
});

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);

  ref.listen<SessionStatus>(sessionStatusProvider, (_, _) {
    refresh.value++;
  });

  ref.onDispose(refresh.dispose);

  return GoRouter(
    initialLocation: ref.read(initialLocationProvider),
    refreshListenable: refresh,
    redirect: (context, state) {
      return redirectFor(
        location: state.matchedLocation,
        session: ref.read(sessionStatusProvider),
      );
    },
    routes: [
      GoRoute(
        path: '/acilis',
        builder: (context, state) {
          return const Scaffold(
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Yanıbaşı'),
                  SizedBox(height: 16),
                  CircularProgressIndicator(),
                ],
              ),
            ),
          );
        },
      ),
      GoRoute(
        path: '/giris',
        builder: (context, state) => const _SignInRoute(),
      ),
      GoRoute(
        path: '/kayit',
        builder: (context, state) => const _SignUpRoute(),
      ),
      GoRoute(
        path: '/sifre-sifirla',
        builder: (context, state) => const _ResetPasswordRoute(),
      ),
      GoRoute(
        path: '/riza',
        builder: (context, state) => const PlaceholderScreen(title: 'Rıza'),
      ),
      GoRoute(
        path: '/baslangic',
        builder: (context, state) =>
            const PlaceholderScreen(title: 'Başlangıç'),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/ana-sayfa',
                builder: (context, state) =>
                    const PlaceholderScreen(title: 'Ana sayfa'),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/takip',
                builder: (context, state) =>
                    const PlaceholderScreen(title: 'Takip'),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/randevular',
                builder: (context, state) =>
                    const PlaceholderScreen(title: 'Randevular'),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profil',
                builder: (context, state) => const _ProfileRoute(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});

class _SignInRoute extends ConsumerWidget {
  const _SignInRoute();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);

    return Scaffold(
      body: SignInView(
        isSubmitting: authState.isLoading,
        errorMessage: authState.hasError
            ? userMessageOf(authState.error!)
            : null,
        onSubmit: (email, password) async {
          await ref
              .read(authControllerProvider.notifier)
              .signIn(email: email, password: password);
        },
        onGoToSignUp: () => context.go('/kayit'),
        onForgotPassword: () => context.go('/sifre-sifirla'),
      ),
    );
  }
}

class _SignUpRoute extends ConsumerWidget {
  const _SignUpRoute();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);

    return Scaffold(
      body: SignUpView(
        isSubmitting: authState.isLoading,
        errorMessage: authState.hasError
            ? userMessageOf(authState.error!)
            : null,
        onSubmit: (displayName, email, password) async {
          await ref
              .read(authControllerProvider.notifier)
              .signUp(
                displayName: displayName,
                email: email,
                password: password,
              );
        },
        onGoToSignIn: () => context.go('/giris'),
      ),
    );
  }
}

class _ResetPasswordRoute extends ConsumerWidget {
  const _ResetPasswordRoute();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final resetState = ref.watch(passwordResetControllerProvider);
    final resetController = ref.read(passwordResetControllerProvider.notifier);

    return Scaffold(
      body: ResetPasswordView(
        codeSent: resetState.step == PasswordResetStep.enterCode,
        email: resetState.email,
        isSubmitting: resetState.isSubmitting,
        errorMessage: resetState.errorMessage,
        infoMessage: resetState.infoMessage,
        onSendCode: resetController.sendCode,
        onConfirm: (code, newPassword) async {
          await resetController.confirm(code: code, newPassword: newPassword);

          final latestState = ref.read(passwordResetControllerProvider);

          if (latestState.step == PasswordResetStep.done && context.mounted) {
            context.go('/ana-sayfa');
          }
        },
        onResendCode: () {
          resetController.resendCode();
        },
        onBackToSignIn: () {
          resetController.reset();
          context.go('/giris');
        },
      ),
    );
  }
}

class _ProfileRoute extends ConsumerWidget {
  const _ProfileRoute();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(supabaseClientProvider).auth.currentUser;
    final authState = ref.watch(authControllerProvider);
    final displayName = user?.userMetadata?['display_name'];

    return Scaffold(
      body: ProfileView(
        displayName: displayName is String ? displayName : null,
        email: user?.email,
        hasConsent: false,
        onSaveDisplayName: (_) async {},
        signOutButton: AppButton(
          label: 'Çıkış yap',
          variant: AppButtonVariant.secondary,
          isLoading: authState.isLoading,
          onPressed: () async {
            await ref.read(authControllerProvider.notifier).signOut();

            if (context.mounted) {
              context.go('/giris');
            }
          },
        ),
      ),
    );
  }
}
