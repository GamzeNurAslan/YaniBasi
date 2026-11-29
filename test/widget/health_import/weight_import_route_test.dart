import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/core/supabase/supabase_providers.dart';
import 'package:yanibasi_app/core/time/clock.dart';
import 'package:yanibasi_app/features/auth/data/auth_repository.dart';
import 'package:yanibasi_app/features/health_import/data/fake_health_connect_data_source.dart';
import 'package:yanibasi_app/features/health_import/data/health_connect_data_source.dart';
import 'package:yanibasi_app/features/measurements/data/measurement_repository.dart';
import 'package:yanibasi_app/features/pregnancy/data/pregnancy_repository.dart';
import 'package:yanibasi_app/features/pregnancy/domain/pregnancy.dart';
import 'package:yanibasi_app/features/profile/data/profile_repository.dart';

import '../../fake/fake_auth_repository.dart';
import '../../fake/fake_measurement_repository.dart';
import '../../fake/fake_pregnancy_repository.dart';
import '../../fake/fake_profile_repository.dart';
import '../../helpers/pump_app.dart';

final _now = DateTime(2026, 11, 25, 10);

Future<FakeMeasurementRepository> pumpTakip(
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
  await tester.tap(find.byTooltip('Kilo aktar'));
  await tester.pumpAndSettle();
  return repo;
}

Future<void> tapButton(WidgetTester tester, String label) async {
  await tester.ensureVisible(find.text(label));
  await tester.pumpAndSettle();
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Takip → Kilo aktar → oku → birini çıkar → ekle → listede', (
    tester,
  ) async {
    final repo = await pumpTakip(tester);
    expect(
      find.text('Prototip: gösterilen kilolar uydurmadır.'),
      findsOneWidget,
    );

    await tapButton(tester, 'Kiloları oku');
    expect(find.text('66,5 kg'), findsOneWidget);
    expect(repo.createCalls, 0);

    await tapButton(tester, '65,8 kg');
    await tapButton(tester, 'Seçilenleri ekle (2)');
    expect(find.text('2 kilo kaydı eklendi.'), findsOneWidget);
    expect(repo.items.map((m) => m.weightKg), unorderedEquals([66.5, 66.2]));

    await tapButton(tester, 'Takibe dön');
    await tester.scrollUntilVisible(
      find.text('66,5 kg'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('66,5 kg'), findsOneWidget);
  });

  testWidgets('hiçbiri seçili değilse ekleme kapalı', (tester) async {
    await pumpTakip(tester);
    await tapButton(tester, 'Kiloları oku');
    for (final kg in ['66,5 kg', '66,2 kg', '65,8 kg']) {
      await tapButton(tester, kg);
    }
    final button = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Seçilenleri ekle (0)'),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('izin yok, Health Connect yok, kayıt yok, hata', (tester) async {
    final source = FakeHealthConnectDataSource(now: _now)
      ..permissionGranted = false;
    await pumpTakip(tester, source: source);
    await tapButton(tester, 'Kiloları oku');
    expect(find.textContaining('izni verilmedi'), findsOneWidget);

    source
      ..permissionGranted = true
      ..available = false;
    await tapButton(tester, 'Kiloları oku');
    expect(find.textContaining('kullanılamıyor'), findsOneWidget);

    source
      ..available = true
      ..errorToThrow = Exception('gizli ayrıntı');
    await tapButton(tester, 'Kiloları oku');
    expect(find.text('Bir şeyler ters gitti. Tekrar dene.'), findsOneWidget);
    expect(find.textContaining('gizli ayrıntı'), findsNothing);
  });

  testWidgets('yeni kayıt yoksa boş durum', (tester) async {
    await pumpTakip(tester, source: FakeHealthConnectDataSource());
    await tapButton(tester, 'Kiloları oku');
    expect(find.text('Aktarılacak yeni kilo kaydı yok.'), findsOneWidget);
  });
}
