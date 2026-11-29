import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:yanibasi_app/app/app.dart';
import 'package:yanibasi_app/app/redirect.dart';
import 'package:yanibasi_app/app/router.dart';
import 'package:yanibasi_app/app/theme.dart';
import 'package:yanibasi_app/core/supabase/supabase_providers.dart';
import 'package:yanibasi_app/features/appointments/data/reminder_scheduler.dart';
import 'package:yanibasi_app/features/tools/data/daily_reminder_scheduler.dart';

import '../fake/fake_daily_notification_port.dart';
import '../fake/fake_reminder_scheduler.dart';

import 'package:flutter_riverpod/misc.dart';

final _initialSession = Provider<SessionStatus>(
  (ref) => SessionStatus.signedIn,
);

final testSessionProvider = NotifierProvider<TestSession, SessionStatus>(
  TestSession.new,
);

/// Testlerde oturum durumunu elle değiştirmek için.
class TestSession extends Notifier<SessionStatus> {
  @override
  SessionStatus build() => ref.watch(_initialSession);

  void set(SessionStatus s) => state = s;
}

final _initialConsent = Provider<ConsentGate>((ref) => ConsentGate.given);

final testConsentProvider = NotifierProvider<TestConsent, ConsentGate>(
  TestConsent.new,
);

class TestConsent extends Notifier<ConsentGate> {
  @override
  ConsentGate build() => ref.watch(_initialConsent);

  void set(ConsentGate c) => state = c;
}

final _initialPregnancy = Provider<PregnancyGate>(
  (ref) => PregnancyGate.active,
);

final testPregnancyProvider = NotifierProvider<TestPregnancy, PregnancyGate>(
  TestPregnancy.new,
);

class TestPregnancy extends Notifier<PregnancyGate> {
  @override
  PregnancyGate build() => ref.watch(_initialPregnancy);

  void set(PregnancyGate g) => state = g;
}

extension PumpApp on WidgetTester {
  Future<void> pumpApp(
    Widget widget, {
    List<Override> overrides = const [],
  }) async {
    await initializeDateFormatting('tr_TR');

    await pumpWidget(
      ProviderScope(
        overrides: overrides,
        child: MaterialApp(
          theme: buildAppTheme(),
          locale: const Locale('tr', 'TR'),
          supportedLocales: const [Locale('tr', 'TR')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: widget,
        ),
      ),
    );
  }

  Future<void> pumpRouterApp({
    String initialLocation = '/ana-sayfa',
    SessionStatus session = SessionStatus.signedIn,
    ConsentGate consent = ConsentGate.given,
    PregnancyGate pregnancy = PregnancyGate.active,
    bool realPregnancyGate = false,
    List<Override> overrides = const [],
  }) async {
    await initializeDateFormatting('tr_TR');

    await pumpWidget(
      ProviderScope(
        overrides: [
          _initialSession.overrideWithValue(session),
          _initialConsent.overrideWithValue(consent),
          _initialPregnancy.overrideWithValue(pregnancy),
          if (!realPregnancyGate)
            pregnancyGateProvider.overrideWith(
              (ref) => ref.watch(testPregnancyProvider),
            ),
          consentGateProvider.overrideWith(
            (ref) => ref.watch(testConsentProvider),
          ),
          sessionStatusProvider.overrideWith(
            (ref) => ref.watch(testSessionProvider),
          ),
          // Gerçek eklenti testlerde çağrılmaz.
          reminderSchedulerProvider.overrideWithValue(FakeReminderScheduler()),
          // YT10: günlük hatırlatmalar testlerde gerçek eklentiye gitmez.
          dailyReminderSchedulerProvider.overrideWithValue(
            DailyReminderScheduler(FakeDailyNotificationPort()),
          ),
          ...overrides,
          initialLocationProvider.overrideWithValue(initialLocation),
        ],
        child: const YanibasiApp(),
      ),
    );
  }
}

extension SessionControl on WidgetTester {
  void setConsent(ConsentGate gate) {
    final container = ProviderScope.containerOf(
      element(find.byType(YanibasiApp)),
    );
    container.read(testConsentProvider.notifier).set(gate);
  }

  void setPregnancy(PregnancyGate gate) {
    final container = ProviderScope.containerOf(
      element(find.byType(YanibasiApp)),
    );
    container.read(testPregnancyProvider.notifier).set(gate);
  }

  void setSession(SessionStatus status) {
    final container = ProviderScope.containerOf(
      element(find.byType(YanibasiApp)),
    );
    container.read(testSessionProvider.notifier).set(status);
  }
}
