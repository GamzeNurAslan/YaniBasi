import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/core/errors/app_failure.dart';
import 'package:yanibasi_app/core/supabase/supabase_providers.dart';
import 'package:yanibasi_app/core/time/clock.dart';
import 'package:yanibasi_app/features/measurements/data/measurement_repository.dart';
import 'package:yanibasi_app/features/measurements/domain/measurement.dart';
import 'package:yanibasi_app/features/measurements/domain/measurement_input.dart';
import 'package:yanibasi_app/features/measurements/domain/measurement_series.dart';
import 'package:yanibasi_app/features/measurements/domain/measurement_type.dart';
import 'package:yanibasi_app/features/measurements/presentation/measurement_filter.dart';
import 'package:yanibasi_app/features/measurements/presentation/measurement_form_controller.dart';
import 'package:yanibasi_app/features/measurements/presentation/measurements_controller.dart';
import 'package:yanibasi_app/features/pregnancy/data/pregnancy_repository.dart';
import 'package:yanibasi_app/features/pregnancy/domain/pregnancy.dart';

import '../../fake/fake_measurement_repository.dart';
import '../../fake/fake_pregnancy_repository.dart';

final _now = DateTime(2026, 11, 1, 10);

final _pregnancy = Pregnancy(
  id: 'p1',
  status: PregnancyStatus.active,
  lmpDate: DateTime(2026, 5, 17),
);

Measurement weight(String id, DateTime at, double kg) => Measurement(
  id: id,
  pregnancyId: 'p1',
  type: MeasurementType.weight,
  measuredAt: at,
  weightKg: kg,
);

final userProvider = NotifierProvider<_User, String?>(_User.new);

class _User extends Notifier<String?> {
  @override
  String? build() => 'user-a';

  void set(String? id) => state = id;
}

ProviderContainer containerWith(
  FakeMeasurementRepository repo, {
  Pregnancy? active,
}) {
  final container = ProviderContainer(
    retry: (_, _) => null,
    overrides: [
      measurementRepositoryProvider.overrideWithValue(repo),
      pregnancyRepositoryProvider.overrideWithValue(
        FakePregnancyRepository(active: active),
      ),
      currentUserIdProvider.overrideWith((ref) => ref.watch(userProvider)),
      clockProvider.overrideWithValue(FixedClock(_now)),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  test('filtre eşitliği: aynı tür ve aralık aynı anahtar', () {
    const a = MeasurementFilter(type: MeasurementType.weight);
    const b = MeasurementFilter(type: MeasurementType.weight);
    const c = MeasurementFilter(range: MeasurementRange.last7Days);
    expect(a, b);
    expect(a.hashCode, b.hashCode);
    expect(a == c, isFalse);
    expect(const MeasurementFilter().range, MeasurementRange.last30Days);
  });

  test('son 30 gün: tür, from ve to repository\'ye gider', () async {
    final repo = FakeMeasurementRepository();
    final container = containerWith(repo, active: _pregnancy);

    await container.read(
      measurementsProvider(
        const MeasurementFilter(type: MeasurementType.bloodPressure),
      ).future,
    );

    expect(repo.lastType, MeasurementType.bloodPressure);
    expect(repo.lastFrom, DateTime(2026, 10, 3));
    expect(repo.lastTo, _now);
  });

  test('gebelik başından beri: from = TDT − 280 gün', () async {
    final repo = FakeMeasurementRepository();
    final container = containerWith(
      repo,
      active: Pregnancy(
        id: 'p1',
        status: PregnancyStatus.active,
        doctorDueDate: DateTime(2027, 2, 28),
      ),
    );

    await container.read(
      measurementsProvider(
        const MeasurementFilter(range: MeasurementRange.sincePregnancyStart),
      ).future,
    );

    expect(repo.lastType, isNull);
    expect(repo.lastFrom, DateTime(2026, 5, 24));
  });

  test('sonuç en yeni önce, aralık dışı kayıt gelmez', () async {
    final repo = FakeMeasurementRepository(
      items: [
        weight('m1', DateTime(2026, 10, 20, 8), 65),
        weight('m2', DateTime(2026, 10, 31, 8), 66),
        weight('m3', DateTime(2026, 9, 1, 8), 63),
      ],
    );
    final container = containerWith(repo, active: _pregnancy);

    final items = await container.read(
      measurementsProvider(const MeasurementFilter()).future,
    );

    expect(items.map((m) => m.id), ['m2', 'm1']);
  });

  test('aktif gebelik yoksa boş liste, repository çağrılmaz', () async {
    final repo = FakeMeasurementRepository(
      items: [weight('m1', DateTime(2026, 10, 31), 66)],
    );
    final container = containerWith(repo);

    final items = await container.read(
      measurementsProvider(const MeasurementFilter()).future,
    );

    expect(items, isEmpty);
    expect(repo.listCalls, 0);
  });

  test('kullanıcı değişince liste yeniden kurulur', () async {
    final repo = FakeMeasurementRepository();
    final container = containerWith(repo, active: _pregnancy);
    const filter = MeasurementFilter();
    final sub = container.listen(measurementsProvider(filter), (_, _) {});
    addTearDown(sub.close);

    await container.read(measurementsProvider(filter).future);
    expect(repo.listCalls, 1);

    container.read(userProvider.notifier).set('user-b');
    await container.read(measurementsProvider(filter).future);
    expect(repo.listCalls, 2);
  });

  test('save id yoksa aktif gebeliğe create, sonra liste yenilenir', () async {
    final repo = FakeMeasurementRepository();
    final container = containerWith(repo, active: _pregnancy);
    const filter = MeasurementFilter();
    final sub = container.listen(measurementsProvider(filter), (_, _) {});
    addTearDown(sub.close);
    await container.read(measurementsProvider(filter).future);

    final input = MeasurementInput(
      type: MeasurementType.weight,
      measuredAt: DateTime(2026, 11, 1, 8),
      weightKg: 66.5,
    );
    await container
        .read(measurementFormControllerProvider.notifier)
        .save(input: input);

    expect(container.read(measurementFormControllerProvider).hasError, false);
    expect(repo.createCalls, 1);
    expect(repo.lastPregnancyId, 'p1');
    expect(repo.lastInput, same(input));
    final items = await container.read(measurementsProvider(filter).future);
    expect(items.single.weightKg, 66.5);
  });

  test('save id varsa update; delete hatası AsyncError olur', () async {
    final repo = FakeMeasurementRepository(
      items: [weight('m1', DateTime(2026, 10, 31, 8), 66)],
    );
    final container = containerWith(repo, active: _pregnancy);
    final controller = container.read(
      measurementFormControllerProvider.notifier,
    );

    await controller.save(
      id: 'm1',
      input: MeasurementInput(
        type: MeasurementType.weight,
        measuredAt: DateTime(2026, 10, 31, 8),
        weightKg: 67,
      ),
    );
    expect(repo.updateCalls, 1);
    expect(repo.createCalls, 0);
    expect(repo.items.single.weightKg, 67);

    repo.errorToThrow = const NetworkFailure();
    await controller.delete('m1');
    final state = container.read(measurementFormControllerProvider);
    expect(state.error, isA<NetworkFailure>());
  });

  test('fetch: kayıt yoksa null', () async {
    final repo = FakeMeasurementRepository();
    final container = containerWith(repo, active: _pregnancy);

    expect(await container.read(measurementProvider('yok').future), isNull);
  });
}
