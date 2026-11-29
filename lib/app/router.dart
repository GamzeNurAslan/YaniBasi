import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/supabase/supabase_providers.dart';
import '../features/tools/presentation/contact_call_button.dart';
import '../features/tools/presentation/tools_screen.dart';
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
import '../features/health_alert/presentation/alert_moment_screen.dart';
import '../features/health_alert/presentation/alert_settings_screen.dart';
import '../features/health_import/presentation/connected_sources_screen.dart';
import '../features/health_import/presentation/health_import_screen.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/checklist/presentation/checklist_screen.dart';
import '../features/measurements/presentation/measurement_form_screen.dart';
import '../features/health_import/domain/health_connect_privacy.dart';
import '../features/health_import/presentation/health_connect_privacy_screen.dart';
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
import 'splash_screen.dart';

final initialLocationProvider = Provider<String>((ref) {
  return '/ana-sayfa';
});

final consentGateProvider = Provider<ConsentGate>((ref) {
  final profile = ref.watch(profileControllerProvider);

  // Riverpod hatadan sonra kendiliğinden yeniden dener; bu sırada `isLoading`
  // ve `hasError` birlikte doğrudur. Hata önceliklidir (#178).
  if (!profile.hasValue) {
    return profile.hasError ? ConsentGate.error : ConsentGate.loading;
  }

  return profile.value?.hasConsentFor(currentConsentVersion) ?? false
      ? ConsentGate.given
      : ConsentGate.missing;
});

/// Gebelik sorgusu yalnızca oturum açık ve rıza tamamken çalışır.
/// Önceki değer varsa (yenileme sırasında) ekran açılışa dönmez. İlk yüklemede
/// hata olursa `error`: gebeliği olan kullanıcı başlangıç formuna düşmez.
final pregnancyGateProvider = Provider<PregnancyGate>((ref) {
  if (ref.watch(sessionStatusProvider) != SessionStatus.signedIn ||
      ref.watch(consentGateProvider) != ConsentGate.given) {
    return PregnancyGate.none;
  }

  final pregnancy = ref.watch(activePregnancyProvider);

  if (pregnancy.hasValue) {
    return pregnancy.value == null ? PregnancyGate.none : PregnancyGate.active;
  }

  return pregnancy.hasError ? PregnancyGate.error : PregnancyGate.loading;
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
        builder: (context, state) => const SplashScreen(),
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
      // BT7.H3: oturumsuz da açılır (redirect.dart `_publicLocations`).
      GoRoute(
        path: HealthConnectPrivacy.route,
        builder: (context, state) => const HealthConnectPrivacyScreen(),
      ),
      // YT-S3: uyarı anı; kabuk dışında tam ekran. `?deneme=1` SMS açmaz.
      GoRoute(
        path: '/uyari',
        pageBuilder: (context, state) => MaterialPage(
          fullscreenDialog: true,
          child: AlertMomentScreen(
            trial: state.uri.queryParameters['deneme'] == '1',
            onClose: () =>
                context.canPop() ? context.pop() : context.go('/ana-sayfa'),
          ),
        ),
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
                    builder: (context, state) => const DangerSignsScreen(
                      contactAction: ContactCallButton(),
                    ),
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
                  // YT7: listede seçili tür forma ön seçili gider.
                  onAddType: (type) => context.go(
                    type == null
                        ? '/takip/yeni'
                        : '/takip/yeni?tur=${type.dbValue}',
                  ),
                  onEdit: (m) => context.go('/takip/${m.id}'),
                  onOpenSymptoms: () => context.go('/takip/belirti'),
                  onImportWeight: () => context.go('/takip/aktar'),
                  onOpenReport: () => context.go('/ana-sayfa/rapor'),
                ),
                routes: [
                  // `yeni` ve `belirti`, `:id`'den önce: aksi hâlde id olarak
                  // eşleşir.
                  // BT7.H4: Health Connect'ten dört tür.
                  GoRoute(
                    path: 'aktar',
                    builder: (context, state) =>
                        HealthImportScreen(onClose: () => context.go('/takip')),
                  ),
                  GoRoute(
                    path: 'belirti',
                    builder: (context, state) => SymptomsScreen(
                      onAdd: () => context.go('/takip/belirti/yeni'),
                      onOpenMeasurements: () => context.go('/takip'),
                      onOpenReport: () => context.go('/ana-sayfa/rapor'),
                    ),
                    routes: [
                      GoRoute(
                        path: 'yeni',
                        builder: (context, state) => SymptomFormScreen(
                          onSaved: () => context.go('/takip/belirti'),
                          onOpenDangerSigns: () =>
                              context.go('/ana-sayfa/tehlike-isaretleri'),
                        ),
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'yeni',
                    builder: (context, state) => MeasurementFormScreen(
                      initialType: MeasurementFormScreen.typeFromQuery(
                        state.uri.queryParameters['tur'],
                      ),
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
                path: '/araclar',
                builder: (context, state) => const ToolsScreen(),
                routes: [
                  GoRoute(
                    path: 'kasilma',
                    builder: (context, state) => const ContractionTimerScreen(),
                  ),
                  GoRoute(
                    path: 'tekme',
                    builder: (context, state) => const KickCounterScreen(),
                  ),
                  GoRoute(
                    path: 'nefes',
                    builder: (context, state) => const BreathingScreen(),
                  ),
                  GoRoute(
                    path: 'yakin',
                    builder: (context, state) => const EmergencyContactScreen(),
                  ),
                  GoRoute(
                    path: 'dogum-plani',
                    builder: (context, state) => const BirthPlanScreen(),
                  ),
                  GoRoute(
                    path: 'su',
                    builder: (context, state) => const WaterScreen(),
                  ),
                  GoRoute(
                    path: 'rutin',
                    builder: (context, state) => const RoutineScreen(),
                  ),
                  GoRoute(
                    path: 'isimler',
                    builder: (context, state) => const BabyNamesScreen(),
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
                  // YT12: Health Connect durumu ve izinleri.
                  GoRoute(
                    path: 'baglantilar',
                    builder: (context, state) => ConnectedSourcesScreen(
                      onReadNow: () => context.go('/takip/aktar'),
                      onOpenAlert: () =>
                          context.go('/profil/baglantilar/uyari'),
                    ),
                    routes: [
                      // YT-S1: "Yakınına haber ver" ayarı.
                      GoRoute(
                        path: 'uyari',
                        builder: (context, state) => AlertSettingsScreen(
                          onEditContact: () => context.go('/araclar/yakin'),
                          onTrial: () => context.push('/uyari?deneme=1'),
                        ),
                      ),
                    ],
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
