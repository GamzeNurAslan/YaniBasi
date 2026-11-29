import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/app/theme.dart';
import 'package:yanibasi_app/core/storage/local_store.dart';
import 'package:yanibasi_app/core/supabase/supabase_providers.dart';
import 'package:yanibasi_app/core/time/clock.dart';
import 'package:yanibasi_app/features/health_import/data/fake_health_connect_data_source.dart';
import 'package:yanibasi_app/features/health_import/data/health_connect_data_source.dart';
import 'package:yanibasi_app/features/health_import/presentation/connected_sources_providers.dart';
import 'package:yanibasi_app/features/health_import/presentation/connected_sources_screen.dart';
import 'package:yanibasi_app/features/health_import/presentation/connected_sources_view.dart';
import 'package:yanibasi_app/features/measurements/domain/measurement_type.dart';

/// YT12: "Bağlı kaynaklar" (PNG 40) — izin durumu sahte kaynakla.
final now = DateTime(2026, 11, 30, 10, 0);

Future<void> pumpScreen(
  WidgetTester tester,
  FakeHealthConnectDataSource source, {
  LocalStore? store,
  VoidCallback? onReadNow,
}) async {
  tester.view.physicalSize = const Size(360, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        healthConnectDataSourceProvider.overrideWithValue(source),
        currentUserIdProvider.overrideWithValue('user-a'),
        clockProvider.overrideWithValue(FixedClock(now)),
        localStoreProvider.overrideWithValue(store ?? InMemoryLocalStore()),
      ],
      child: MaterialApp(
        theme: buildAppTheme(),
        home: ConnectedSourcesScreen(onReadNow: onReadNow),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('uyarı satırı', uyariSatiriTestleri);
  testWidgets('verilen ve verilmeyen izinler ayrı gösterilir', (tester) async {
    await pumpScreen(
      tester,
      FakeHealthConnectDataSource(
        granted: {
          MeasurementType.weight,
          MeasurementType.bloodPressure,
          MeasurementType.pulse,
        },
      ),
    );
    expect(find.text('Bağlı'), findsOneWidget);
    expect(find.bySemanticsLabel('Kilo, izin var'), findsOneWidget);
    expect(find.bySemanticsLabel('Tansiyon, izin var'), findsOneWidget);
    expect(find.bySemanticsLabel('Nabız, izin var'), findsOneWidget);
    expect(find.bySemanticsLabel('Kan şekeri, izin yok'), findsOneWidget);
    expect(find.text('Henüz yok'), findsOneWidget);
    expect(find.text(ConnectedSourcesView.privacyNote), findsOneWidget);
  });

  testWidgets('izin yoksa "İzin yok"; İzinler izin ister ve durumu yeniler', (
    tester,
  ) async {
    final source = FakeHealthConnectDataSource(permissionGranted: false);
    await pumpScreen(tester, source);
    expect(find.text('İzin yok'), findsOneWidget);
    expect(find.bySemanticsLabel('Kilo, izin yok'), findsOneWidget);

    source.permissionGranted = true;
    await tester.tap(find.text('İzinler'));
    await tester.pumpAndSettle();
    expect(find.text('Bağlı'), findsOneWidget);
    expect(find.bySemanticsLabel('Kilo, izin var'), findsOneWidget);
  });

  testWidgets('Health Connect yoksa durum ve not; düğmeler yok', (
    tester,
  ) async {
    await pumpScreen(tester, FakeHealthConnectDataSource(available: false));
    expect(find.text('Yok'), findsOneWidget);
    expect(find.text(ConnectedSourcesView.unavailableNote), findsOneWidget);
    expect(find.text('Şimdi oku'), findsNothing);
  });

  testWidgets('son okuma yerelden okunur; Şimdi oku aktarıma gider', (
    tester,
  ) async {
    final store = InMemoryLocalStore();
    await store.write(
      healthLastReadKey('user-a'),
      DateTime(2026, 11, 30, 9, 20).toUtc().toIso8601String(),
    );
    var opened = 0;
    await pumpScreen(
      tester,
      FakeHealthConnectDataSource(),
      store: store,
      onReadNow: () => opened++,
    );
    expect(find.text('Bugün, 09:20'), findsOneWidget);
    await tester.tap(find.text('Şimdi oku'));
    expect(opened, 1);
  });

  test('son okuma etiketi: bugün, dün, tarih, yok', () {
    expect(ConnectedSourcesView.lastReadLabel(null, now), 'Henüz yok');
    expect(
      ConnectedSourcesView.lastReadLabel(DateTime(2026, 11, 29, 18, 5), now),
      'Dün, 18:05',
    );
    expect(
      ConnectedSourcesView.lastReadLabel(DateTime(2026, 11, 28, 8, 0), now),
      '28.11.2026, 08:00',
    );
  });
}

void uyariSatiriTestleri() {
  testWidgets('YT-S: "Yakınına haber ver" satırı durumla görünür', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    var opened = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: ConnectedSourcesView(
            available: true,
            granted: const {},
            lastRead: null,
            now: now,
            onReadNow: () {},
            onPermissions: () {},
            alertEnabled: false,
            onOpenAlert: () => opened++,
          ),
        ),
      ),
    );
    expect(
      find.text('Kapalı · nabız sınırını sen belirlersin'),
      findsOneWidget,
    );
    await tester.tap(find.text('Yakınına haber ver'));
    expect(opened, 1);
  });
}
