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
import 'package:yanibasi_app/features/health_alert/presentation/alert_moment_view.dart';
import 'package:yanibasi_app/features/health_alert/presentation/alert_settings_view.dart';
import 'package:yanibasi_app/features/health_alert/presentation/heart_rate_alert_providers.dart';
import 'package:yanibasi_app/features/health_alert/presentation/heart_rate_alert_watcher.dart';
import 'package:yanibasi_app/features/health_import/data/fake_health_connect_data_source.dart';
import 'package:yanibasi_app/features/health_import/data/health_connect_data_source.dart';
import 'package:yanibasi_app/features/health_import/domain/health_import.dart';
import 'package:yanibasi_app/features/health_import/domain/health_point.dart';
import 'package:yanibasi_app/features/profile/data/profile_repository.dart';
import 'package:yanibasi_app/features/tools/domain/local_models.dart';

import '../../fake/fake_profile_repository.dart';

/// YT-S1 ayar, YT-S3 uyarı anı ve tetikleme (seçenek A).
final now = DateTime(2026, 11, 30, 18, 0);
const rule = HeartRateAlertRule(enabled: true, thresholdBpm: 120, minutes: 10);
const contact = EmergencyContact(
  name: 'Mehmet',
  phone: '0532 123 45 67',
  relation: 'Eşim',
);

Widget host(Widget child) => MaterialApp(
  theme: buildAppTheme(),
  home: Scaffold(body: child),
);

/// Yüksek nabız serisi: son 10 dakikada 3 örnek (sahte kaynak).
List<HealthPoint> highSeries() => [
  for (final m in [9, 5, 0])
    HealthPoint(
      kind: HealthPointKind.heartRate,
      recordId: 'hr',
      at: now.subtract(Duration(minutes: m)),
      value: 130,
      sourceApp: 'com.sec.android.app.shealth',
    ),
];

Future<InMemoryLocalStore> storeWith({
  HeartRateAlertRule? r,
  bool withContact = true,
}) async {
  final store = InMemoryLocalStore();
  if (r != null) {
    await store.write(userKey('u1', 'hr_alert_rule'), r.toJsonString());
  }
  if (withContact) {
    await store.write(userKey('u1', 'contact'), contact.toJsonString());
  }
  return store;
}

List<Override> overrides(
  LocalStore store, {
  List<HealthPoint>? points,
  FakeHealthConnectDataSource? source,
  List<Uri>? launched,
  bool launchOk = true,
}) => [
  localStoreProvider.overrideWithValue(store),
  currentUserIdProvider.overrideWithValue('u1'),
  clockProvider.overrideWithValue(FixedClock(now)),
  healthConnectDataSourceProvider.overrideWithValue(
    source ?? FakeHealthConnectDataSource(points: points ?? highSeries()),
  ),
  profileRepositoryProvider.overrideWithValue(FakeProfileRepository()),
  alertLauncherProvider.overrideWithValue((uri) async {
    launched?.add(uri);
    return launchOk;
  }),
];

void main() {
  group('canlı nabız (YT-S4)', canliNabizTestleri);
  group('uyarı anı görünümü', () {
    testWidgets('geri sayım biter → onExpire; düğme metinleri', (tester) async {
      var expired = 0;
      await tester.pumpWidget(
        host(
          AlertMomentView(
            minutes: 10,
            contactName: 'Mehmet',
            seconds: 3,
            onCancel: () {},
            onSendNow: () {},
            onExpire: () => expired++,
            onCall112: () {},
          ),
        ),
      );
      expect(
        find.text('Nabzın 10 dakikadır belirlediğin sınırın üstünde'),
        findsOneWidget,
      );
      expect(find.text('İyiyim, iptal et'), findsOneWidget);
      expect(find.text('Şimdi yaz: Mehmet'), findsOneWidget);
      expect(find.text('0:03'), findsOneWidget);
      await tester.pump(const Duration(seconds: 3));
      expect(expired, 1);
      await tester.pump(const Duration(seconds: 3));
      expect(expired, 1);
    });

    testWidgets('iptal → onExpire çağrılmaz', (tester) async {
      var expired = 0;
      var cancelled = 0;
      await tester.pumpWidget(
        host(
          AlertMomentView(
            minutes: 10,
            contactName: 'Mehmet',
            seconds: 3,
            onCancel: () => cancelled++,
            onSendNow: () {},
            onExpire: () => expired++,
            onCall112: () {},
          ),
        ),
      );
      await tester.tap(find.text('İyiyim, iptal et'));
      await tester.pump(const Duration(seconds: 5));
      expect(cancelled, 1);
      expect(expired, 0);
    });

    testWidgets('deneme kipinde süre dolunca mesaj açılmaz', (tester) async {
      var expired = 0;
      await tester.pumpWidget(
        host(
          AlertMomentView(
            minutes: 10,
            contactName: 'Mehmet',
            seconds: 2,
            trial: true,
            onCancel: () {},
            onSendNow: () {},
            onExpire: () => expired++,
            onCall112: () {},
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 2));
      expect(expired, 0);
      expect(find.text(AlertMomentView.trialDone), findsOneWidget);
    });
  });

  group('uyarı anı ekranı', () {
    testWidgets('şimdi yaz → SMS adresi doğru; mesajda değer yok', (
      tester,
    ) async {
      final launched = <Uri>[];
      var closed = 0;
      await tester.pumpWidget(
        ProviderScope(
          overrides: overrides(await storeWith(r: rule), launched: launched),
          child: MaterialApp(
            theme: buildAppTheme(),
            home: AlertMomentScreen(onClose: () => closed++),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
      await tester.tap(find.text('Şimdi yaz: Mehmet'));
      await tester.pump();
      final uri = launched.single;
      expect(uri.scheme, 'sms');
      expect(uri.path, '05321234567');
      final body = Uri.decodeComponent(uri.query.substring('body='.length));
      expect(body, startsWith('Saatindeki nabız ölçümü 10 dakikadır'));
      expect(body, isNot(contains('130')));
      expect(body, isNot(contains('120')));
      expect(closed, 1);
    });

    testWidgets('SMS açılamazsa mesaj ve "Ara"; iptalde launcher yok', (
      tester,
    ) async {
      final launched = <Uri>[];
      await tester.pumpWidget(
        ProviderScope(
          overrides: overrides(
            await storeWith(r: rule),
            launched: launched,
            launchOk: false,
          ),
          child: MaterialApp(
            theme: buildAppTheme(),
            home: const AlertMomentScreen(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump();
      await tester.tap(find.text('Şimdi yaz: Mehmet'));
      await tester.pump();
      expect(find.text(AlertMomentScreen.smsFailed), findsOneWidget);
      expect(find.text('Ara'), findsOneWidget);
    });
  });

  group('tetikleme', () {
    test(
      'sahte kaynak: yüksek seri → tetikler, bekleyen olur, an yazılır',
      () async {
        final store = await storeWith(r: rule);
        final container = ProviderContainer(overrides: overrides(store));
        addTearDown(container.dispose);
        final decision = await container
            .read(heartRateAlertCheckerProvider)
            .check();
        expect(decision, AlertDecision.trigger);
        expect(container.read(pendingAlertProvider), isTrue);
        expect(await store.read(userKey('u1', 'hr_alert_last')), isNotNull);
        // Soğuma: hemen tekrar tetiklemez.
        container.read(pendingAlertProvider.notifier).clear();
        expect(
          await container.read(heartRateAlertCheckerProvider).check(),
          AlertDecision.coolingDown,
        );
      },
    );

    test('kural kapalıysa okuma yapılmaz', () async {
      final source = FakeHealthConnectDataSource(points: highSeries());
      final container = ProviderContainer(
        overrides: overrides(await storeWith(), source: source),
      );
      addTearDown(container.dispose);
      expect(
        await container.read(heartRateAlertCheckerProvider).check(),
        AlertDecision.inactive,
      );
      expect(source.readCalls, 0);
    });

    testWidgets('izleyici: uyarı bekleyince onAlert; arka planda kontrol yok', (
      tester,
    ) async {
      var alerts = 0;
      final source = FakeHealthConnectDataSource(points: highSeries());
      await tester.pumpWidget(
        ProviderScope(
          overrides: overrides(await storeWith(r: rule), source: source),
          child: MaterialApp(
            home: HeartRateAlertWatcher(
              onAlert: () => alerts++,
              child: const SizedBox(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(alerts, 1);

      // Arka plan: zamanlayıcı durur, okuma yapılmaz.
      final calls = source.readCalls;
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump(HeartRateAlertWatcher.interval * 2);
      expect(source.readCalls, calls);
      await tester.pumpWidget(const SizedBox());
    });
  });

  group('ayar ekranı', () {
    Widget settings({
      HeartRateAlertRule r = const HeartRateAlertRule(),
      EmergencyContact? c = contact,
      List<HeartRateAlertRule>? saved,
      VoidCallback? onEditContact,
    }) => host(
      AlertSettingsView(
        rule: r,
        contact: c,
        userName: 'Ayşe',
        onChanged: (x) => saved?.add(x),
        onEditContact: onEditContact ?? () {},
        onTrial: () {},
      ),
    );

    Future<void> big(WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
    }

    testWidgets('alanlar boş; boşken anahtar ve deneme pasif', (tester) async {
      await big(tester);
      await tester.pumpWidget(settings());
      final sw = tester.widget<SwitchListTile>(find.byType(SwitchListTile));
      expect(sw.onChanged, isNull);
      expect(find.text('Açmak için iki değeri de yaz.'), findsOneWidget);
      final fields = tester.widgetList<TextFormField>(
        find.byType(TextFormField),
      );
      expect(fields.every((f) => f.controller!.text.isEmpty), isTrue);
      expect(
        find.textContaining('… dakikadır belirlediği sınırın üzerinde'),
        findsOneWidget,
      );
    });

    testWidgets('kişi yokken yönlendirme düğmesi', (tester) async {
      await big(tester);
      var edit = 0;
      await tester.pumpWidget(settings(c: null, onEditContact: () => edit++));
      await tester.tap(find.text('Önce acil durum kişisi ekle'));
      expect(edit, 1);
    });

    testWidgets('değerler geçerli → anahtar açılır ve kaydedilir', (
      tester,
    ) async {
      await big(tester);
      final saved = <HeartRateAlertRule>[];
      await tester.pumpWidget(settings(saved: saved));
      await tester.enterText(find.byType(TextFormField).first, '120');
      await tester.enterText(find.byType(TextFormField).last, '10');
      await tester.pump();
      expect(saved.last.thresholdBpm, 120);
      expect(saved.last.minutes, 10);
      expect(saved.last.enabled, isFalse);
      await tester.tap(find.byType(SwitchListTile));
      expect(saved.last.enabled, isTrue);
      expect(
        find.text(
          'Saatindeki nabız ölçümü 10 dakikadır belirlediği sınırın '
          'üzerinde. Ulaşmayı dene. (Yanıbaşı, Ayşe)',
        ),
        findsOneWidget,
      );
    });

    testWidgets('aralık dışı değer hata gösterir, kaydetmez', (tester) async {
      await big(tester);
      await tester.pumpWidget(settings());
      await tester.enterText(find.byType(TextFormField).first, '59');
      await tester.pump();
      expect(find.text('60 ile 220 arasında olmalı.'), findsOneWidget);
    });
  });
}

/// YT-S4 cihaz denemesi: `HEALTH_FAKE_HR` ile sahte kaynağın canlı nabzı.
void canliNabizTestleri() {
  test(
    'canlı nabız (130) uyarıyı tetikler; kapalıyken (0) tetiklemez',
    () async {
      for (final (hr, expected) in [
        (130, AlertDecision.trigger),
        (0, AlertDecision.notEnoughData),
      ]) {
        final container = ProviderContainer(
          overrides: overrides(
            await storeWith(r: rule),
            source: FakeHealthConnectDataSource(now: now, liveHeartRate: hr),
          ),
        );
        addTearDown(container.dispose);
        expect(
          await container.read(heartRateAlertCheckerProvider).check(),
          expected,
        );
      }
    },
  );

  test('canlı nabız serisi aktarım listesinde görünmez', () async {
    final source = FakeHealthConnectDataSource(liveHeartRate: 130);
    final points = await source.readPoints(
      from: now.subtract(const Duration(days: 30)),
      to: now,
    );
    expect(points.length, 15);
    final readings = buildHealthReadings(
      points: points,
      from: now.subtract(const Duration(days: 30)),
      now: now,
    );
    expect(readings, isEmpty);
  });
}
