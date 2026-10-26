import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/presentation/reset_password_screen.dart';
import '../features/auth/presentation/sign_in_screen.dart';
import '../features/auth/presentation/sign_up_screen.dart';
import '../features/consent/domain/consent_texts.dart';
import '../features/consent/presentation/consent_screen.dart';
import '../features/profile/presentation/profile_controller.dart';
import '../features/profile/presentation/profile_screen.dart';
import '../core/supabase/supabase_providers.dart';
import 'app_shell.dart';
import 'redirect.dart';
import 'placeholder_screen.dart';

final initialLocationProvider = Provider<String>((ref) {
  return '/ana-sayfa';
});

final consentGateProvider = Provider<ConsentGate>((ref) {
  final profile = ref.watch(profileControllerProvider);
  if (profile.isLoading && !profile.hasValue) return ConsentGate.loading;
  // Profil okunamazsa rıza yok sayılır; yanlışlıkla "var" denmez.
  return profile.value?.hasConsentFor(currentConsentVersion) ?? false
      ? ConsentGate.given
      : ConsentGate.missing;
});

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen(sessionStatusProvider, (_, _) => refresh.value++);
  ref.listen(consentGateProvider, (_, _) => refresh.value++);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    initialLocation: ref.watch(initialLocationProvider),
    refreshListenable: refresh,
    redirect: (context, state) => redirectFor(
      location: state.matchedLocation,
      session: ref.read(sessionStatusProvider),
      consent: ref.read(consentGateProvider),
    ),
    routes: [
      GoRoute(
        path: '/acilis',
        builder: (context, state) {
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Yanıbaşı',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 16),
                  const CircularProgressIndicator(),
                ],
              ),
            ),
          );
        },
      ),
      GoRoute(
        path: '/giris',
        builder: (context, state) => const SignInScreen(),
      ),
      GoRoute(
        path: '/kayit',
        builder: (context, state) => const SignUpScreen(),
      ),
      GoRoute(
        path: '/sifre-sifirla',
        builder: (context, state) => const ResetPasswordScreen(),
      ),
      GoRoute(
        path: '/riza',
        builder: (context, state) => const ConsentScreen(),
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
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
