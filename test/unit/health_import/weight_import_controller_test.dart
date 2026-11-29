import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/core/errors/app_failure.dart';
import 'package:yanibasi_app/core/supabase/supabase_providers.dart';
import 'package:yanibasi_app/core/time/clock.dart';
import 'package:yanibasi_app/features/health_import/data/fake_health_connect_data_source.dart';
import 'package:yanibasi_app/features/health_import/data/health_connect_data_source.dart';
import 'package:yanibasi_app/features/health_import/domain/weight_import.dart';
import 'package:yanibasi_app/features/health_import/domain/weight_import_status.dart';
import 'package:yanibasi_app/features/health_import/presentation/weight_import_controller.dart';
import 'package:yanibasi_app/features/measurements/data/measurement_repository.dart';
import 'package:yanibasi_app/features/measurements/domain/measurement_input.dart';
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

/// [failAfter] kayıttan sonra ağ hatası verir.
class _FailingRepository extends FakeMeasurementRepository {
  int? failAfter;

  @override
  Future<void> create({
    required String pregnancyId,
    required MeasurementInput input,
  }) {
    errorToThrow = failAfter != null && createCalls >= failAfter!
        ? const NetworkFailure()
        : null;
    return super.create(pregnancyId: pregnancyId, input: input);
  }
}

class Setup {
  Setup({
    FakeHealthConnectDataSource? source,
    FakeMeasurementRepository? repo,
    bool noPregnancy = false,
  }) : source = source ?? FakeHealthConnectDataSource(now: _now),
       repo = repo ?? FakeMeasurementRepository() {
    c = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        healthConnectDataSourceProvider.overrideWithValue(this.source),
        measurementRepositoryProvider.overrideWithValue(this.repo),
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
    addTearDown(c.dispose);
    c.listen(weightImportControllerProvider, (_, _) {});
  }

  final FakeHealthConnectDataSource source;
  final FakeMeasurementRepository repo;
  late final ProviderContainer c;

  WeightImportState get state => c.read(weightImportControllerProvider);
  WeightImportController get controller =>
      c.read(weightImportControllerProvider.notifier);
}

void main() {
  test('varsayılan kaynak uydurmadır', () {
    final c = ProviderContainer(
      overrides: [clockProvider.overrideWithValue(FixedClock(_now))],
    );
    addTearDown(c.dispose);
    expect(c.read(healthConnectDataSourceProvider).isFake, isTrue);
  });

  test('okuma hiçbir şey kaydetmez; yalnızca kilo sorgulanır', () async {
    final s = Setup();
    await s.controller.scan();

    expect(s.state.status, WeightImportStatus.ready);
    expect(s.state.candidates.map((e) => e.weightKg), [66.5, 66.2, 65.8]);
    expect(s.repo.createCalls, 0);
    expect(s.repo.lastType, MeasurementType.weight);
    expect(s.source.lastFrom, DateTime(2026, 10, 26));
    expect(s.source.lastTo, _now);
  });

  test('yalnızca seçilenler aktif gebeliğe yazılır', () async {
    final s = Setup();
    await s.controller.scan();
    final chosen = s.state.candidates.first;
    await s.controller.import([chosen]);

    expect(s.state.status, WeightImportStatus.done);
    expect(s.state.importedCount, 1);
    expect(s.repo.lastPregnancyId, 'p1');
    final saved = s.repo.items.single;
    expect(saved.type, MeasurementType.weight);
    expect(saved.weightKg, 66.5);
    expect(saved.note, weightImportNote);
  });

  test('yeniden okunca aktarılmış kayıtlar listelenmez', () async {
    final s = Setup();
    await s.controller.scan();
    await s.controller.import(s.state.candidates);
    expect(s.repo.items, hasLength(3));

    await s.controller.scan();
    expect(s.state.status, WeightImportStatus.ready);
    expect(s.state.candidates, isEmpty);
  });

  test('Health Connect yok: okunmaz', () async {
    final s = Setup(source: FakeHealthConnectDataSource(available: false));
    await s.controller.scan();
    expect(s.state.status, WeightImportStatus.unavailable);
    expect(s.source.readCalls, 0);
  });

  test('izin reddi: okunmaz, hata sayılmaz', () async {
    final s = Setup(
      source: FakeHealthConnectDataSource(now: _now, permissionGranted: false),
    );
    await s.controller.scan();
    expect(s.state.status, WeightImportStatus.denied);
    expect(s.state.error, isNull);
    expect(s.source.readCalls, 0);
  });

  test('okuma hatası gösterilir, yeniden denenebilir', () async {
    final s = Setup();
    s.source.errorToThrow = Exception('eklenti');
    await s.controller.scan();
    expect(s.state.error, isNotNull);
    expect(s.state.isBusy, isFalse);

    s.source.errorToThrow = null;
    await s.controller.scan();
    expect(s.state.status, WeightImportStatus.ready);
    expect(s.state.error, isNull);
  });

  test('yarıda kalan yazma: yazılan düşer, kalan yeniden denenir', () async {
    final repo = _FailingRepository()..failAfter = 1;
    final s = Setup(repo: repo);
    await s.controller.scan();
    await s.controller.import(s.state.candidates);

    expect(s.state.status, WeightImportStatus.ready);
    expect(s.state.error, isA<NetworkFailure>());
    expect(s.state.importedCount, 1);
    expect(s.state.candidates, hasLength(2));

    repo.failAfter = null;
    await s.controller.import(s.state.candidates);
    expect(s.state.status, WeightImportStatus.done);
    expect(s.state.importedCount, 3);
    expect(repo.items, hasLength(3));
  });

  test('aktif gebelik yoksa okunmaz', () async {
    final s = Setup(noPregnancy: true);
    await s.controller.scan();
    expect(s.state.error, isA<ValidationFailure>());
    expect(s.source.readCalls, 0);
  });

  test('yazma sırasında kullanıcı değişirse kalanlar yazılmaz', () async {
    final s = Setup();
    await s.controller.scan();
    final all = s.state.candidates;
    s.repo.gate = Completer<void>();
    final running = s.controller.import(all);
    await pumpEventQueue();
    expect(s.repo.createCalls, 1);

    s.c.read(userProvider.notifier).set('user-b');
    await pumpEventQueue();
    s.repo.gate!.complete();
    await running;

    expect(s.repo.createCalls, 1);
    expect(s.state.status, WeightImportStatus.idle);
    expect(s.state.candidates, isEmpty);
  });
}
