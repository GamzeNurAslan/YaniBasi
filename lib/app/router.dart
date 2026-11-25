import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/supabase/supabase_providers.dart';
import '../features/appointments/presentation/appointment_detail_screen.dart';
import '../features/appointments/presentation/appointment_form_screen.dart';
import '../features/appointments/presentation/appointments_screen.dart';
import '../features/auth/presentation/reset_password_screen.dart';
import '../features/auth/presentation/sign_in_screen.dart';
import '../features/auth/presentation/sign_up_screen.dart';
import '../features/consent/domain/consent_texts.dart';
import '../features/consent/presentation/consent_screen.dart';
import '../features/content/presentation/danger_signs_screen.dart';
import '../features/content/presentation/week_detail_screen.dart';
import '../features/content/presentation/week_detail_view.dart';
import '../features/health_import/presentation/weight_import_screen.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/checklist/presentation/checklist_screen.dart';
import '../features/measurements/presentation/measurement_form_screen.dart';
import '../features/measurements/presentation/measurement_list_screen.dart';
import '../features/pregnancy/presentation/active_pregnancy_controller.dart';
import '../features/pregnancy/presentation/onboarding_screen.dart';
import '../features/pregnancy/presentation/pregnancy_calendar_screen.dart';
import '../features/pregnancy/presentation/pregnancy_edit_screen.dart';
import '../features/profile/presentation/profile_controller.dart';
import '../features/profile/presentation/profile_screen.dart';
import '../features/report/domain/report_data.dart';
import '../features/report/presentation/report_options_screen.dart';
import '../features/report/presentation/report_preview_screen.dart';
import '../features/symptoms/presentation/symptom_form_screen.dart';
import '../features/symptoms/presentation/symptoms_screen.dart';
import 'app_shell.dart';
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
                    path: 'hazirlik',
                    builder: (context, state) => const ChecklistScreen(),
                  ),
                  GoRoute(
                    path: 'rapor',
                    builder: (context, state) => ReportOptionsScreen(
                      // Seçenekler URL'ye yazılmaz, `extra` ile taşınır.
                      onPreview: (options) => context.go(
                        '/ana-sayfa/rapor/onizleme',
                        extra: options,
                      ),
                    ),
                    routes: [
                      GoRoute(
                        path: 'onizleme',
                        // `extra` yoksa (ör. yeniden başlatma) seçime dön.
                        redirect: (context, state) =>
                            state.extra is ReportOptions
                            ? null
                            : '/ana-sayfa/rapor',
                        builder: (context, state) => ReportPreviewScreen(
                          options: state.extra! as ReportOptions,
                        ),
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'tehlike-isaretleri',
                    builder: (context, state) => const DangerSignsScreen(),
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
                builder: (context, state) => MeasurementListScreen(
                  onAdd: () => context.go('/takip/yeni'),
                  onEdit: (m) => context.go('/takip/${m.id}'),
                  onOpenSymptoms: () => context.go('/takip/belirti'),
                  onImportWeight: () => context.go('/takip/kilo-aktar'),
                ),
                routes: [
                  // `yeni` ve `belirti`, `:id`'den önce: aksi hâlde id olarak
                  // eşleşir.
                  GoRoute(
                    path: 'kilo-aktar',
                    builder: (context, state) =>
                        WeightImportScreen(onClose: () => context.go('/takip')),
                  ),
                  GoRoute(
                    path: 'belirti',
                    builder: (context, state) => SymptomsScreen(
                      onAdd: () => context.go('/takip/belirti/yeni'),
                    ),
                    routes: [
                      GoRoute(
                        path: 'yeni',
                        builder: (context, state) => SymptomFormScreen(
                          onSaved: () => context.go('/takip/belirti'),
                        ),
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'yeni',
                    builder: (context, state) => MeasurementFormScreen(
                      onSaved: () => context.go('/takip'),
                    ),
                  ),
                  GoRoute(
                    path: ':id',
                    builder: (context, state) => MeasurementFormScreen(
                      id: state.pathParameters['id'],
                      onSaved: () => context.go('/takip'),
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/randevular',
                builder: (context, state) => AppointmentsScreen(
                  onAdd: () => context.go('/randevular/yeni'),
                  onOpen: (id) => context.go('/randevular/$id'),
                ),
                routes: [
                  // `yeni`, `:id`'den önce: aksi hâlde id olarak eşleşir.
                  GoRoute(
                    path: 'yeni',
                    builder: (context, state) => AppointmentFormScreen(
                      onSaved: (id) => context.go('/randevular/$id'),
                    ),
                  ),
                  GoRoute(
                    path: ':id',
                    builder: (context, state) {
                      final id = state.pathParameters['id']!;
                      return AppointmentDetailScreen(
                        id: id,
                        onEdit: () => context.go('/randevular/$id/duzenle'),
                        onDeleted: () => context.go('/randevular'),
                      );
                    },
                    routes: [
                      GoRoute(
                        path: 'duzenle',
                        builder: (context, state) => AppointmentFormScreen(
                          id: state.pathParameters['id'],
                          onSaved: (id) => context.go('/randevular/$id'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profil',
                builder: (context, state) => const ProfileScreen(),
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
