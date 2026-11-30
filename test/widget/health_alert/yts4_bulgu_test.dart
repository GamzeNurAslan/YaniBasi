import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/app/theme.dart';
import 'package:yanibasi_app/core/storage/local_store.dart';
import 'package:yanibasi_app/core/supabase/supabase_providers.dart';
import 'package:yanibasi_app/core/time/clock.dart';
import 'package:yanibasi_app/features/health_alert/domain/heart_rate_alert.dart';
import 'package:yanibasi_app/features/health_alert/presentation/alert_moment_screen.dart';
import 'package:yanibasi_app/features/health_alert/presentation/alert_settings_view.dart';
import 'package:yanibasi_app/features/health_alert/presentation/heart_rate_alert_providers.dart';
import 'package:yanibasi_app/features/health_alert/presentation/heart_rate_alert_watcher.dart';
import 'package:yanibasi_app/features/health_import/data/fake_health_connect_data_source.dart';
import 'package:yanibasi_app/features/health_import/data/health_connect_data_source.dart';
import 'package:yanibasi_app/features/profile/data/profile_repository.dart';
import 'package:yanibasi_app/features/tools/domain/local_models.dart';

import '../../fake/fake_profile_repository.dart';

/// YT-S4 telefon bulgusu (2026-11-30): telefondaki değerler 60 atım/dk, 5 dk;
/// sahte kaynak canlı nabız 130 (`HEALTH_FAKE_HR=130`).
final now = DateTime(2026, 11, 30, 9, 0);
const on = HeartRateAlertRule(enabled: true, thresholdBpm: 60, minutes: 5);
const off = HeartRateAlertRule(thresholdBpm: 60, minutes: 5);
const contact = EmergencyContact(name: 'Deneme', phone: '0532 000 00 00');

Future<InMemoryLocalStore> store({
  HeartRateAlertRule rule = on,
  DateTime? last,
}) async {
  final s = InMemoryLocalStore();
  await s.write(userKey('u1', 'hr_alert_rule'), rule.toJsonString());
  await s.write(userKey('u1', 'contact'), contact.toJsonString());
  if (last != null) {
    await s.write(alertLastKey('u1'), last.toUtc().toIso8601String());
  }
  return s;
}

List<Override> overrides(LocalStore s, {FakeHealthConnectDataSource? source}) =>
    [
      localStoreProvider.overrideWithValue(s),
      currentUserIdProvider.overrideWithValue('u1'),
      clockProvider.overrideWithValue(FixedClock(now)),
      healthConnectDataSourceProvider.overrideWithValue(
        source ?? FakeHealthConnectDataSource(liveHeartRate: 130),
      ),
      profileRepositoryProvider.overrideWithValue(FakeProfileRepository()),
      alertLauncherProvider.overrideWithValue((_) async => true),
    ];

void main() {
  test(
    '(c) telefondaki değerlerle (60, 5 dk) canlı nabız 130 tetikler',
    () async {
      final s = await store();
      final c = ProviderContainer(overrides: overrides(s));
      addTearDown(c.dispose);
      expect(
        await c.read(heartRateAlertCheckerProvider).check(),
        AlertDecision.trigger,
      );
      expect(await s.read(alertLastKey('u1')), isNotNull);
    },
  );

  testWidgets('(a) deneme ekranı soğuma başlatmaz (süre dolsa da)', (
    tester,
  ) async {
    final s = await store();
    await tester.pumpWidget(
      ProviderScope(
        overrides: overrides(s),
        child: MaterialApp(
          theme: buildAppTheme(),
          home: const AlertMomentScreen(trial: true),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 61));
    expect(await s.read(alertLastKey('u1')), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('(d) uyarı ekranı açıkken kontrol yapılmaz, soğuma başlamaz; '
      'ekran kapanınca tetikler', (tester) async {
    final s = await store();
    final c = ProviderContainer(overrides: overrides(s));
    addTearDown(c.dispose);
    Widget app(Widget home) => UncontrolledProviderScope(
      container: c,
      child: MaterialApp(theme: buildAppTheme(), home: home),
    );
    await tester.pumpWidget(app(const AlertMomentScreen(trial: true)));
    await tester.pump();
    expect(c.read(openAlertScreensProvider), 1);

    final checker = c.read(heartRateAlertCheckerProvider);
    late AlertDecision whileOpen;
    await tester.runAsync(() async => whileOpen = await checker.check());
    expect(whileOpen, AlertDecision.screenOpen);
    expect(await s.read(alertLastKey('u1')), isNull);
    expect(c.read(pendingAlertProvider), isFalse);

    // Deneme kapandı (ekran ağaçtan çıktı).
    await tester.pumpWidget(app(const SizedBox()));
    await tester.pump();
    expect(c.read(openAlertScreensProvider), 0);
    late AlertDecision afterClose;
    await tester.runAsync(() async => afterClose = await checker.check());
    expect(afterClose, AlertDecision.trigger);
  });

  test('anahtar kapalıdan açığa alınınca soğuma sıfırlanır', () async {
    final s = await store(last: now.subtract(const Duration(minutes: 5)));
    final c = ProviderContainer(overrides: overrides(s));
    addTearDown(c.dispose);
    final checker = c.read(heartRateAlertCheckerProvider);
    expect(await checker.check(), AlertDecision.coolingDown);

    final notifier = c.read(heartRateAlertRuleProvider.notifier);
    await c.read(heartRateAlertRuleProvider.future);
    await notifier.save(off);
    // Kapatmak soğumayı silmez.
    expect(await s.read(alertLastKey('u1')), isNotNull);
    await notifier.save(on);
    expect(await s.read(alertLastKey('u1')), isNull);
    expect(await checker.check(), AlertDecision.trigger);
  });

  testWidgets('(b) anahtar açılınca kontrol çalışır ve uyarı açılır', (
    tester,
  ) async {
    final s = await store(rule: off);
    final c = ProviderContainer(overrides: overrides(s));
    addTearDown(c.dispose);
    var alerts = 0;
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: MaterialApp(
          home: HeartRateAlertWatcher(
            onAlert: () => alerts++,
            child: const SizedBox(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(alerts, 0);
    await tester.runAsync(
      () => c.read(heartRateAlertRuleProvider.notifier).save(on),
    );
    // İzleyicinin kontrolü (yerel depo okuma) tamamlansın.
    for (var i = 0; i < 5 && alerts == 0; i++) {
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump();
    }
    expect(alerts, 1);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('(b) uygulamaya dönünce kontrol çalışır', (tester) async {
    final s = await store();
    final source = FakeHealthConnectDataSource(liveHeartRate: 130);
    await tester.pumpWidget(
      ProviderScope(
        overrides: overrides(s, source: source),
        child: MaterialApp(
          home: HeartRateAlertWatcher(onAlert: () {}, child: const SizedBox()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final before = source.readCalls;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(source.readCalls, greaterThan(before));
    await tester.pumpWidget(const SizedBox());
  });

  test('ayar ekranı soğumayı yazar; 30 dk dolunca yazmaz', () {
    final last = DateTime(2026, 11, 30, 8, 12);
    expect(
      AlertSettingsView.cooldownText(last, DateTime(2026, 11, 30, 8, 20)),
      'Son uyarı 08:12 · yeni uyarı en erken 08:42',
    );
    expect(
      AlertSettingsView.cooldownText(last, DateTime(2026, 11, 30, 8, 42)),
      isNull,
    );
    expect(AlertSettingsView.cooldownText(null, now), isNull);
  });
}
