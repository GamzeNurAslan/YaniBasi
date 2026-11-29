// BT7.H4: okuma → seçim → yazma denetleyicisi.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/core/errors/app_failure.dart';
import 'package:yanibasi_app/core/supabase/supabase_providers.dart';
import 'package:yanibasi_app/core/time/clock.dart';
import 'package:yanibasi_app/features/health_import/data/fake_health_connect_data_source.dart';
import 'package:yanibasi_app/features/health_import/data/health_connect_data_source.dart';
import 'package:yanibasi_app/features/health_import/domain/health_import.dart';
import 'package:yanibasi_app/features/health_import/presentation/health_import_controller.dart';
import 'package:yanibasi_app/features/measurements/data/measurement_repository.dart';
import 'package:yanibasi_app/features/measurements/domain/measurement_type.dart';
import 'package:yanibasi_app/features/pregnancy/data/pregnancy_repository.dart';
import 'package:yanibasi_app/features/pregnancy/domain/pregnancy.dart';

import '../../fake/fake_measurement_repository.dart';
import '../../fake/fake_pregnancy_repository.dart';

final _now = DateTime(2026, 11, 25, 10);

final userProvider = NotifierProvider<_User, String?>(_User.new);

class _User extends Notifier<String?> {
  @override
  String? build() => 'user-a';

  void set(String? id) => state = id;
}

class Setup {
  Setup({FakeHealthConnectDataSource? source, bool noPregnancy = false})
    : source = source ?? FakeHealthConnectDataSource(now: _now),
      repo = FakeMeasurementRepository() {
    c = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        healthConnectDataSourceProvider.overrideWithValue(this.source),
        measurementRepositoryProvider.overrideWithValue(repo),
        pregnancyRepositoryProvider.overrideWithValue(
          FakePregnancyRepository(
            active: noPregnancy
                ? null
                : Pregnancy(
                    id: 'p1',
                    status: PregnancyStatus.active,
                    lmpDate: DateTime(2026, 5, 17),
                  ),
          ),
        ),
        currentUserIdProvider.overrideWith((ref) => ref.watch(userProvider)),
        clockProvider.overrideWithValue(FixedClock(_now)),
      ],
    );
    sub = c.listen(healthImportControllerProvider, (_, _) {});
  }

  final FakeHealthConnectDataSource source;
  final FakeMeasurementRepository repo;
  late final ProviderContainer c;
  late final ProviderSubscription<HealthImportState> sub;

  HealthImportState get state => c.read(healthImportControllerProvider);
  HealthImportController get controller =>
      c.read(healthImportControllerProvider.notifier);

  void dispose() {
    sub.close();
    c.dispose();
  }
}

void main() {
  late Setup s;
  tearDown(() => s.dispose());

  test(
    'demo verisi: dört tür okunur, nabız serisi yok, kayıt yazılmaz',
    () async {
      s = Setup();
      await s.controller.scan();
      expect(s.state.status, HealthImportStatus.ready);
      expect(
        s.state.readings.map((r) => r.type).toSet(),
        MeasurementType.values.toSet(),
      );
      expect(
        s.state.readings.where((r) => r.externalId == 'hr:demo-hrs'),
        isEmpty,
      );
      expect(s.repo.importCalls, 0);
      expect(s.source.lastFrom, DateTime(2026, 10, 26));
      expect(s.repo.lastImportedFrom, DateTime(2026, 10, 26));
    },
  );

  test('daha önce aktarılanlar "zaten eklendi" ve seçilemez', () async {
    s = Setup();
    s.repo.importedIds.add('w:demo-w2');
    await s.controller.scan();
    final w2 = s.state.readings.firstWhere((r) => r.externalId == 'w:demo-w2');
    expect(w2.alreadyImported, isTrue);
    expect(w2.selectable, isFalse);
  });

  test(
    'seçilenler kaynağı ve kimliğiyle yazılır; kan şekeri bağlamıyla',
    () async {
      s = Setup();
      await s.controller.scan();
      final bp = s.state.readings.firstWhere(
        (r) => r.externalId == 'bp:demo-bp1',
      );
      final bg = s.state.readings.firstWhere(
        (r) => r.externalId == 'bg:demo-bg1',
      );
      await s.controller.import(
        [bp, bg],
        glucoseContexts: {bg.externalId: GlucoseContext.fasting},
      );
      expect(s.state.status, HealthImportStatus.done);
      expect(s.state.importedCount, 2);
      expect(s.repo.importedIds, {'bp:demo-bp1', 'bg:demo-bg1'});
      final saved = {for (final m in s.repo.items) m.type: m};
      expect(saved[MeasurementType.bloodPressure]!.systolicMmhg, 112);
      expect(
        saved[MeasurementType.bloodGlucose]!.glucoseContext,
        GlucoseContext.fasting,
      );
      expect(s.repo.lastPregnancyId, 'p1');
    },
  );

  test('bağlamı seçilmemiş kan şekeri yazılmaz', () async {
    s = Setup();
    await s.controller.scan();
    final bg = s.state.readings.firstWhere(
      (r) => r.externalId == 'bg:demo-bg1',
    );
    await s.controller.import([bg]);
    expect(s.repo.importCalls, 0);
    expect(s.state.status, HealthImportStatus.ready);
  });

  test('aynı kayıt sunucuda zaten varsa atlanır ve sayılır', () async {
    s = Setup();
    await s.controller.scan();
    // Ekran açıkken başka bir cihazdan aktarılmış gibi.
    s.repo.importedIds.add('w:demo-w1');
    final weights = s.state.readings
        .where((r) => r.type == MeasurementType.weight)
        .toList();
    await s.controller.import(weights);
    expect(s.state.importedCount, 1);
    expect(s.state.skippedCount, 1);
    expect(s.repo.items, hasLength(1));
  });

  test('izin yok, Health Connect yok, gebelik yok, okuma hatası', () async {
    final source = FakeHealthConnectDataSource(now: _now)
      ..permissionGranted = false;
    s = Setup(source: source);
    await s.controller.scan();
    expect(s.state.status, HealthImportStatus.denied);
    expect(source.readCalls, 0);

    source
      ..permissionGranted = true
      ..available = false;
    await s.controller.scan();
    expect(s.state.status, HealthImportStatus.unavailable);

    source
      ..available = true
      ..errorToThrow = const NetworkFailure();
    await s.controller.scan();
    expect(s.state.error, isA<NetworkFailure>());
  });

  test('gebelik yoksa okuma yapılmaz', () async {
    s = Setup(noPregnancy: true);
    await s.controller.scan();
    expect(s.state.error, isA<ValidationFailure>());
    expect(s.source.readCalls, 0);
  });

  test(
    'yazarken hata: yazılanlar işaretlenir, kalanlar yeniden denenebilir',
    () async {
      s = Setup();
      await s.controller.scan();
      final weights = s.state.readings
          .where((r) => r.type == MeasurementType.weight)
          .toList();
      s.repo.errorToThrow = const NetworkFailure();
      await s.controller.import(weights);
      expect(s.state.status, HealthImportStatus.ready);
      expect(s.state.error, isA<NetworkFailure>());
      expect(s.state.readings.where((r) => r.alreadyImported), isEmpty);

      s.repo.errorToThrow = null;
      await s.controller.import(weights);
      expect(s.state.status, HealthImportStatus.done);
      expect(s.state.importedCount, 2);
    },
  );

  test('kullanıcı değişince önceki kullanıcının okuması atılır', () async {
    s = Setup();
    await s.controller.scan();
    expect(s.state.readings, isNotEmpty);
    s.c.read(userProvider.notifier).set('user-b');
    expect(s.state.readings, isEmpty);
    expect(s.state.status, HealthImportStatus.idle);
  });
}
