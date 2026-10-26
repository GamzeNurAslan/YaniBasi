import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'app_shell.dart';
import 'placeholder_screen.dart';

final initialLocationProvider = Provider<String>((ref) {
  return '/ana-sayfa';
});

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: ref.watch(initialLocationProvider),
    routes: [
      GoRoute(
        path: '/acilis',
        builder: (context, state) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        },
      ),
      GoRoute(
        path: '/giris',
        builder: (context, state) => const PlaceholderScreen(title: 'Giriş'),
      ),
      GoRoute(
        path: '/kayit',
        builder: (context, state) => const PlaceholderScreen(title: 'Kayıt'),
      ),
      GoRoute(
        path: '/sifre-sifirla',
        builder: (context, state) =>
            const PlaceholderScreen(title: 'Şifre sıfırla'),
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
                builder: (context, state) =>
                    const PlaceholderScreen(title: 'Profil'),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
