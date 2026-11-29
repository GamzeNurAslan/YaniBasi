// #178: oturum açıkken ağ yoksa açılışta mesaj ve "Tekrar dene".
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:yanibasi_app/app/router.dart';
import 'package:yanibasi_app/app/splash_screen.dart';
import 'package:yanibasi_app/app/theme.dart';
import 'package:yanibasi_app/core/errors/app_failure.dart';
import 'package:yanibasi_app/core/supabase/supabase_providers.dart';
import 'package:yanibasi_app/core/time/clock.dart';
import 'package:yanibasi_app/features/appointments/presentation/appointments_providers.dart';
import 'package:yanibasi_app/features/checklist/presentation/checklist_providers.dart';
import 'package:yanibasi_app/features/consent/domain/consent_texts.dart';
import 'package:yanibasi_app/features/content/data/weekly_content_source.dart';
import 'package:yanibasi_app/features/content/domain/weekly_content.dart';
import 'package:yanibasi_app/features/pregnancy/data/pregnancy_repository.dart';
import 'package:yanibasi_app/features/pregnancy/domain/pregnancy.dart';
import 'package:yanibasi_app/features/profile/data/profile_repository.dart';
import 'package:yanibasi_app/features/profile/domain/profile.dart';

import '../../fake/fake_pregnancy_repository.dart';
import '../../fake/fake_profile_repository.dart';
import '../../helpers/finders.dart';

final _message = const NetworkFailure().userMessage;

/// Kapılar gerçek; Riverpod'un otomatik yeniden denemesi de varsayılan.
Future<(FakeProfileRepository, FakePregnancyRepository)> pumpStart(
  WidgetTester tester, {
  Object? profileError,
  Object? pregnancyError,
  Completer<void>? gate,
  bool consent = true,
}) async {
  await initializeDateFormatting('tr_TR');
  final profiles =
      FakeProfileRepository(
          profile: Profile(
            id: 'u1',
            displayName: 'Ayşe',
            healthDataConsentAt: consent ? DateTime(2026, 10, 20) : null,
            consentVersion: consent ? currentConsentVersion : null,
          ),
        )
        ..errorToThrow = profileError
        ..gate = gate;
  final pregnancies = FakePregnancyRepository(
    active: Pregnancy(
      id: 'p1',
      status: PregnancyStatus.active,
      lmpDate: DateTime(2026, 5, 17),
    ),
  )..errorToThrow = pregnancyError;
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sessionStatusProvider.overrideWithValue(SessionStatus.signedIn),
        currentUserIdProvider.overrideWithValue('u1'),
        profileRepositoryProvider.overrideWithValue(profiles),
        pregnancyRepositoryProvider.overrideWithValue(pregnancies),
        clockProvider.overrideWithValue(FixedClock(DateTime(2026, 11, 25))),
        weeklyContentProvider.overrideWith(
          (ref) async => const WeeklyContentFile(
            schemaVersion: 1,
            contentVersion: 'test',
            sources: [],
            weeks: [],
          ),
        ),
        nextAppointmentProvider.overrideWith((ref) async => null),
        checklistProgressProvider.overrideWith(
          (ref) async => (done: 0, total: 30),
        ),
      ],
      child: Consumer(
        builder: (context, ref, _) => MaterialApp.router(
          theme: buildAppTheme(),
          locale: const Locale('tr', 'TR'),
          supportedLocales: const [Locale('tr', 'TR')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          routerConfig: ref.watch(routerProvider),
        ),
      ),
    ),
  );
  await settle(tester);
  return (profiles, pregnancies);
}

/// Gösterge sonsuz döndüğü için pumpAndSettle kullanılmaz.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 20));
  }
}

void main() {
  testWidgets('profil okunamazsa rıza ekranı değil hata ve Tekrar dene', (
    tester,
  ) async {
    final (_, pregnancies) = await pumpStart(
      tester,
      profileError: const NetworkFailure(),
    );
    expect(find.text(_message), findsOneWidget);
    expect(find.text('Tekrar dene'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);

    // Otomatik denemeler bittikten sonra da rıza ekranına düşmez.
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(seconds: 10));
    }
    expect(find.text(_message), findsOneWidget);
    expect(find.byType(SplashScreen), findsOneWidget);
    // Rıza bilinmeden gebelik sorgulanmaz.
    expect(pregnancies.fetchCalls, 0);
  });

  testWidgets('gebelik okunamazsa başlangıç formu değil hata', (tester) async {
    await pumpStart(tester, pregnancyError: const NetworkFailure());
    expect(find.text(_message), findsOneWidget);
    expect(find.text('Hoş geldin, birlikte başlayalım'), findsNothing);
  });

  testWidgets('ağ gelince Tekrar dene uygulamayı açar', (tester) async {
    final (profiles, _) = await pumpStart(
      tester,
      profileError: const NetworkFailure(),
    );
    profiles.errorToThrow = null;
    await tester.tap(find.text('Tekrar dene'));
    await tester.pumpAndSettle();
    expect(greetingText('Ayşe'), findsOneWidget);
  });

  testWidgets('gebelik hatasında da Tekrar dene açar', (tester) async {
    final (_, pregnancies) = await pumpStart(
      tester,
      pregnancyError: const NetworkFailure(),
    );
    pregnancies.errorToThrow = null;
    await tester.tap(find.text('Tekrar dene'));
    await tester.pumpAndSettle();
    expect(greetingText('Ayşe'), findsOneWidget);
  });

  testWidgets('ağ gelince dokunmadan da kendiliğinden açılır', (tester) async {
    final (profiles, _) = await pumpStart(
      tester,
      profileError: const NetworkFailure(),
    );
    profiles.errorToThrow = null;
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
    expect(greetingText('Ayşe'), findsOneWidget);
  });

  testWidgets('Tekrar dene: gösterge, yine hata olursa mesaj geri gelir', (
    tester,
  ) async {
    final (profiles, _) = await pumpStart(
      tester,
      profileError: const NetworkFailure(),
    );
    final gate = profiles.gate = Completer<void>();
    await tester.tap(find.text('Tekrar dene'));
    await settle(tester);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Tekrar dene'), findsNothing);

    gate.complete();
    profiles.gate = null;
    await settle(tester);
    expect(find.text(_message), findsOneWidget);
  });

  testWidgets('yanıt hiç gelmezse 20 sn sonra mesaj; gelince açılır', (
    tester,
  ) async {
    final gate = Completer<void>();
    await pumpStart(tester, gate: gate);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pump(const Duration(seconds: 19));
    expect(find.text('Tekrar dene'), findsNothing);

    await tester.pump(const Duration(seconds: 2));
    expect(find.text(_message), findsOneWidget);

    gate.complete();
    await tester.pumpAndSettle();
    expect(greetingText('Ayşe'), findsOneWidget);
  });

  testWidgets('ağ dışı hatada kendi mesajı, teknik ayrıntı yok', (
    tester,
  ) async {
    await pumpStart(tester, profileError: Exception('gizli ayrıntı'));
    expect(find.text(const UnknownFailure().userMessage), findsOneWidget);
    expect(find.textContaining('gizli'), findsNothing);
  });

  testWidgets('rıza gerçekten yoksa rıza ekranı açılır', (tester) async {
    final (_, pregnancies) = await pumpStart(tester, consent: false);
    await tester.pumpAndSettle();
    expect(find.byType(SplashScreen), findsNothing);
    expect(find.text('Sağlık verilerinin işlenmesi'), findsOneWidget);
    expect(pregnancies.fetchCalls, 0);
  });
}
