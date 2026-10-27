import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/errors/app_failure.dart';
import '../core/supabase/supabase_providers.dart';
import '../features/auth/data/auth_repository.dart';
import '../features/auth/presentation/auth_controller.dart';
import '../features/auth/presentation/password_reset_controller.dart';
import '../features/auth/presentation/reset_password_view.dart';
import '../features/auth/presentation/sign_in_view.dart';
import '../features/auth/presentation/sign_out_button.dart';
import '../features/auth/presentation/sign_up_view.dart';
import '../features/consent/domain/consent_texts.dart';
import '../features/consent/presentation/consent_screen.dart';
import '../features/content/presentation/week_detail_screen.dart';
import '../features/content/presentation/week_detail_view.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/pregnancy/presentation/active_pregnancy_controller.dart';
import '../features/pregnancy/presentation/onboarding_screen.dart';
import '../features/pregnancy/presentation/pregnancy_calendar_screen.dart';
import '../features/pregnancy/presentation/pregnancy_edit_screen.dart';
import '../features/profile/presentation/profile_controller.dart';
import '../features/profile/presentation/profile_view.dart';
import 'app_shell.dart';
import 'placeholder_screen.dart';
import 'redirect.dart';

final initialLocationProvider = Provider<String>((ref) {
  return '/ana-sayfa';
});

final consentGateProvider = Provider<ConsentGate>((ref) {
  final profile = ref.watch(profileControllerProvider);

  if (profile.isLoading && !profile.hasValue) {
    return ConsentGate.loading;
  }

  return profile.value?.hasConsentFor(currentConsentVersion) ?? false
      ? ConsentGate.given
      : ConsentGate.missing;
});

/// Gebelik sorgusu yalnızca oturum açık ve rıza tamamken çalışır.
/// Önceki değer varsa (yenileme sırasında) ekran açılışa dönmez; ilk yüklemede
/// hata olursa kullanıcı başlangıç formunda takılmaz, `none` sayılır.
final pregnancyGateProvider = Provider<PregnancyGate>((ref) {
  if (ref.watch(sessionStatusProvider) != SessionStatus.signedIn ||
      ref.watch(consentGateProvider) != ConsentGate.given) {
    return PregnancyGate.none;
  }

  final pregnancy = ref.watch(activePregnancyProvider);

  if (pregnancy.hasValue) {
    return pregnancy.value == null ? PregnancyGate.none : PregnancyGate.active;
  }

  return pregnancy.isLoading ? PregnancyGate.loading : PregnancyGate.none;
});

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);

  ref.listen<SessionStatus>(sessionStatusProvider, (_, _) {
    refresh.value++;
  });

  ref.listen<ConsentGate>(consentGateProvider, (_, _) {
    refresh.value++;
  });

  ref.listen<PregnancyGate>(pregnancyGateProvider, (_, _) {
    refresh.value++;
  });

  ref.onDispose(refresh.dispose);

  return GoRouter(
    initialLocation: ref.watch(initialLocationProvider),
    refreshListenable: refresh,
    redirect: (context, state) {
      return redirectFor(
        location: state.matchedLocation,
        session: ref.read(sessionStatusProvider),
        consent: ref.read(consentGateProvider),
        pregnancy: ref.read(pregnancyGateProvider),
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
        builder: (context, state) => const ConsentScreen(),
      ),
      GoRoute(
        path: '/baslangic',
        builder: (context, state) => const OnboardingScreen(),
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
                builder: (context, state) => const HomeScreen(),
                routes: [
                  GoRoute(
                    path: 'takvim',
                    builder: (context, state) =>
                        const PregnancyCalendarScreen(),
                  ),
                  GoRoute(
                    path: 'hafta/:hafta',
                    builder: (context, state) {
                      final week = int.tryParse(
                        state.pathParameters['hafta'] ?? '',
                      );
                      return Scaffold(
                        appBar: AppBar(title: const Text('Haftalık içerik')),
                        body: week == null
                            ? WeekDetailView(
                                week: 0,
                                content: null,
                                sources: const [],
                                onOpenSource: (_) {},
                              )
                            : WeekDetailScreen(week: week),
                      );
                    },
                  ),
                ],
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
                routes: [
                  GoRoute(
                    path: 'gebelik',
                    builder: (context, state) => PregnancyEditScreen(
                      onSaved: () => context.go('/profil'),
                    ),
                  ),
                ],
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

    ref.listen(passwordResetControllerProvider, (previous, next) {
      if (next.step == PasswordResetStep.done &&
          previous?.step != PasswordResetStep.done) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Şifren güncellendi.')));
        resetController.reset();
        context.go('/ana-sayfa');
      }
    });

    return Scaffold(
      body: ResetPasswordView(
        codeSent: resetState.step == PasswordResetStep.enterCode,
        email: resetState.email,
        isSubmitting: resetState.isSubmitting,
        errorMessage: resetState.errorMessage,
        infoMessage: resetState.infoMessage,
        onSendCode: resetController.sendCode,
        onConfirm: (code, newPassword) {
          return resetController.confirm(code: code, newPassword: newPassword);
        },
        onResendCode: resetController.resendCode,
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
    final profileState = ref.watch(profileControllerProvider);
    final authRepository = ref.watch(authRepositoryProvider);
    final displayName = profileState.value?.displayName;

    return Scaffold(
      body: ProfileView(
        displayName: displayName,
        email: authRepository.currentEmail,
        hasConsent: ref.watch(consentGateProvider) == ConsentGate.given,
        onEditPregnancy: () => context.go('/profil/gebelik'),
        onSaveDisplayName: (_) async {},
        signOutButton: const SignOutButton(),
      ),
    );
  }
}
