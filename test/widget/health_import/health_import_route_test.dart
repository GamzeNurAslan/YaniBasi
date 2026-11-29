// BT7.H4: Takip → Health Connect'ten aktar (yeni tasarım, 360 dp, 1.3 ölçek).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/core/storage/local_store.dart';
import 'package:yanibasi_app/features/health_import/presentation/connected_sources_providers.dart';
import 'package:yanibasi_app/core/supabase/supabase_providers.dart';
import 'package:yanibasi_app/core/time/clock.dart';
import 'package:yanibasi_app/features/auth/data/auth_repository.dart';
import 'package:yanibasi_app/features/health_import/data/fake_health_connect_data_source.dart';
import 'package:yanibasi_app/features/health_import/data/health_connect_data_source.dart';
import 'package:yanibasi_app/features/health_import/domain/health_connect_privacy.dart';
import 'package:yanibasi_app/features/health_import/domain/health_import.dart';
import 'package:yanibasi_app/features/health_import/presentation/health_import_view.dart';
import 'package:yanibasi_app/features/measurements/data/measurement_repository.dart';
import 'package:yanibasi_app/features/measurements/domain/measurement_type.dart';
import 'package:yanibasi_app/features/pregnancy/data/pregnancy_repository.dart';
import 'package:yanibasi_app/features/pregnancy/domain/pregnancy.dart';
import 'package:yanibasi_app/features/profile/data/profile_repository.dart';

import '../../fake/fake_auth_repository.dart';
import '../../fake/fake_measurement_repository.dart';
import '../../fake/fake_pregnancy_repository.dart';
import '../../fake/fake_profile_repository.dart';
import '../../helpers/pump_app.dart';

final _now = DateTime(2026, 11, 25, 10);

Future<FakeMeasurementRepository> pumpImport(
  WidgetTester tester, {
  FakeHealthConnectDataSource? source,
}) async {
  // 360×800 dp, yazı ölçeği 1,3 (tasarım kuralı).
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  tester.platformDispatcher.textScaleFactorTestValue = 1.3;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  final repo = FakeMeasurementRepository();
  await tester.pumpRouterApp(
    initialLocation: '/takip',
    overrides: [
      healthConnectDataSourceProvider.overrideWithValue(
        source ?? FakeHealthConnectDataSource(now: _now),
      ),
      measurementRepositoryProvider.overrideWithValue(repo),
      profileRepositoryProvider.overrideWithValue(FakeProfileRepository()),
      authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
      pregnancyRepositoryProvider.overrideWithValue(
        FakePregnancyRepository(
          active: Pregnancy(
            id: 'p1',
            status: PregnancyStatus.active,
            lmpDate: DateTime(2026, 5, 17),
          ),
        ),
      ),
      currentUserIdProvider.overrideWithValue('u1'),
      clockProvider.overrideWithValue(FixedClock(_now)),
    ],
  );
  await tester.pumpAndSettle();
  await tester.tap(find.byTooltip('Health Connect\'ten aktar'));
  await tester.pumpAndSettle();
  return repo;
}

/// Liste tembel kurulur: aranan öğe ekranda değilse en üstten aşağı kaydırılır.
/// Alt çubuktaki düğmeler listenin dışında, hep görünür.
Future<Finder> reveal(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    final list = find.descendant(
      of: find.byKey(HealthImportView.listKey),
      matching: find.byType(Scrollable),
    );
    await tester.drag(list.first, const Offset(0, 5000));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(finder, 200, scrollable: list.first);
  }
  await tester.ensureVisible(finder.last);
  await tester.pumpAndSettle();
  return finder.last;
}

Future<void> tapText(WidgetTester tester, String text) async {
  final finder = await reveal(tester, find.text(text));
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Finder addButton(int n) =>
    find.widgetWithText(FilledButton, 'Seçilenleri ekle ($n)');

void main() {
  group('YT12', yt12Testleri);
  testWidgets(
    'oku → dört tür çipleri, seri yok, nabız notu; hiçbir şey yazılmaz',
    (tester) async {
      final repo = await pumpImport(tester);
      expect(find.text(HealthImportView.fakeNote), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tapText(tester, 'Kayıtları oku');
      expect(find.text('Kilo (2)'), findsOneWidget);
      expect(find.text('Tansiyon (1)'), findsOneWidget);
      expect(find.text('Kan şekeri (1)'), findsOneWidget);
      // Dinlenme + tek örnekli; üç örnekli seri listede yok.
      expect(find.text('Nabız (2)'), findsOneWidget);
      expect(find.text('Nabız · dinlenme'), findsOneWidget);
      expect(find.textContaining('112/72'), findsOneWidget);
      expect(find.textContaining('91'), findsNothing);
      expect(await reveal(tester, find.text(pulseSeriesNote)), findsOneWidget);
      expect(repo.importCalls, 0);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'kan şekeri bağlamı seçilmeden ekleme kapalı; seçince açılır ve yazılır',
    (tester) async {
      final repo = await pumpImport(tester);
      await tapText(tester, 'Kayıtları oku');

      // Altı seçilebilir kayıt; kan şekeri bağlamsız → düğme kapalı, ipucu var.
      expect(tester.widget<FilledButton>(addButton(6)).onPressed, isNull);
      expect(
        await reveal(tester, find.text(HealthImportView.glucoseHint)),
        findsOneWidget,
      );

      await tapText(tester, 'Açlık');
      expect(tester.widget<FilledButton>(addButton(6)).onPressed, isNotNull);

      await tester.tap(addButton(6));
      await tester.pumpAndSettle();
      expect(find.text('6 kayıt eklendi.'), findsOneWidget);
      expect(
        repo.items.map((m) => m.type).toSet(),
        MeasurementType.values.toSet(),
      );
      final glucose = repo.items.firstWhere(
        (m) => m.type == MeasurementType.bloodGlucose,
      );
      expect(glucose.glucoseContext, GlucoseContext.fasting);
      expect(repo.importedIds, hasLength(6));
    },
  );

  testWidgets(
    'kan şekerini seçimden çıkarınca bağlam gerekmez; türü gizleme listeden kaldırır',
    (tester) async {
      final repo = await pumpImport(tester);
      await tapText(tester, 'Kayıtları oku');
      await tapText(tester, 'Kan şekeri');
      expect(find.text('Açlık'), findsNothing);
      expect(tester.widget<FilledButton>(addButton(5)).onPressed, isNotNull);

      await tapText(tester, 'Tansiyon (1)');
      expect(find.textContaining('112/72'), findsNothing);
      expect(repo.importCalls, 0);
    },
  );

  testWidgets('zaten aktarılmış kayıt soluk ve seçilemez', (tester) async {
    final source = FakeHealthConnectDataSource(now: _now);
    final repo = FakeMeasurementRepository()..importedIds.add('w:demo-w2');
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpRouterApp(
      initialLocation: '/takip/aktar',
      overrides: [
        healthConnectDataSourceProvider.overrideWithValue(source),
        measurementRepositoryProvider.overrideWithValue(repo),
        profileRepositoryProvider.overrideWithValue(FakeProfileRepository()),
        authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
        pregnancyRepositoryProvider.overrideWithValue(
          FakePregnancyRepository(
            active: Pregnancy(
              id: 'p1',
              status: PregnancyStatus.active,
              lmpDate: DateTime(2026, 5, 17),
            ),
          ),
        ),
        currentUserIdProvider.overrideWithValue('u1'),
        clockProvider.overrideWithValue(FixedClock(_now)),
      ],
    );
    await tester.pumpAndSettle();
    await tapText(tester, 'Kayıtları oku');
    expect(find.text('Zaten eklendi'), findsOneWidget);
    // Altı kayıttan biri zaten var: beş seçili.
    expect(addButton(5), findsOneWidget);
  });

  testWidgets('izin yok, Health Connect yok, kayıt yok, hata metni gizli', (
    tester,
  ) async {
    final source = FakeHealthConnectDataSource(now: _now)
      ..permissionGranted = false;
    await pumpImport(tester, source: source);
    await tapText(tester, 'Kayıtları oku');
    expect(find.textContaining('izni verilmedi'), findsOneWidget);

    source
      ..permissionGranted = true
      ..available = false;
    await tapText(tester, 'Kayıtları oku');
    expect(find.textContaining('kullanılamıyor'), findsOneWidget);

    source
      ..available = true
      ..errorToThrow = Exception('gizli ayrıntı');
    await tapText(tester, 'Kayıtları oku');
    expect(find.text('Bir şeyler ters gitti. Tekrar dene.'), findsOneWidget);
    expect(find.textContaining('gizli ayrıntı'), findsNothing);
  });

  testWidgets('kayıt yoksa boş durum; gizlilik bağlantısı ekranı açar', (
    tester,
  ) async {
    await pumpImport(tester, source: FakeHealthConnectDataSource());
    await tapText(tester, 'Kayıtları oku');
    expect(find.text('Aktarılacak yeni kayıt yok.'), findsOneWidget);

    await tapText(tester, 'Health Connect ve gizlilik');
    expect(find.text(HealthConnectPrivacy.title), findsOneWidget);
    // pageBack() İngilizce "Back" ipucunu arar; uygulama Türkçe.
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Aktarılacak yeni kayıt yok.'), findsOneWidget);
  });
}

void yt12Testleri() {
  testWidgets('YT12: okuma "Son okuma" anını yerelde saklar (değer yok)', (
    tester,
  ) async {
    await pumpImport(tester);
    await tapText(tester, 'Kayıtları oku');
    final container = ProviderScope.containerOf(
      tester.element(find.byType(HealthImportView)),
    );
    final raw = await container
        .read(localStoreProvider)
        .read(healthLastReadKey('u1'));
    expect(DateTime.parse(raw!).toLocal(), _now);
  });

  testWidgets('YT12: "Hiçbirini seçme" / "Tümünü seç" seçimi değiştirir', (
    tester,
  ) async {
    await pumpImport(tester);
    await tapText(tester, 'Kayıtları oku');
    expect(find.text('Seçilenleri ekle (6)'), findsOneWidget);
    await tester.tap(await reveal(tester, find.text('Hiçbirini seçme')));
    await tester.pumpAndSettle();
    expect(find.text('Seçilenleri ekle (0)'), findsOneWidget);
    await tester.tap(await reveal(tester, find.text('Tümünü seç')));
    await tester.pumpAndSettle();
    expect(find.text('Seçilenleri ekle (6)'), findsOneWidget);
  });
}
