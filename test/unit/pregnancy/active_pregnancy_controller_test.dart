import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/core/errors/app_failure.dart';
import 'package:yanibasi_app/core/supabase/supabase_providers.dart';
import 'package:yanibasi_app/features/pregnancy/data/pregnancy_repository.dart';
import 'package:yanibasi_app/features/pregnancy/domain/pregnancy.dart';
import 'package:yanibasi_app/features/pregnancy/presentation/active_pregnancy_controller.dart';

import '../../fake/fake_pregnancy_repository.dart';

class _TestUser extends Notifier<String?> {
  @override
  String? build() => 'user-a';

  void set(String? value) => state = value;
}

final _testUserProvider = NotifierProvider<_TestUser, String?>(_TestUser.new);

ProviderContainer make(FakePregnancyRepository repo) {
  final container = ProviderContainer(
    retry: (_, _) =>
        null, // Riverpod 3 hatalı sağlayıcıyı varsayılan olarak yeniden dener

    overrides: [
      pregnancyRepositoryProvider.overrideWithValue(repo),
      currentUserIdProvider.overrideWith((ref) => ref.watch(_testUserProvider)),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

Pregnancy aktif({String id = 'p1'}) => Pregnancy(
  id: id,
  status: PregnancyStatus.active,
  lmpDate: DateTime(2026, 6, 1),
);

void main() {
  test('oturum yoksa null döner ve repository çağrılmaz', () async {
    final repo = FakePregnancyRepository();
    final c = make(repo);
    c.read(_testUserProvider.notifier).set(null);
    expect(await c.read(activePregnancyProvider.future), isNull);
    expect(repo.fetchCalls, 0);
  });

  test('aktif gebeliği okur', () async {
    final repo = FakePregnancyRepository(active: aktif());
    final c = make(repo);
    final p = await c.read(activePregnancyProvider.future);
    expect(p?.id, 'p1');
  });

  test(
    'create sonrası yeni veri state\'te (tarihler repository\'ye gider)',
    () async {
      final repo = FakePregnancyRepository();
      final c = make(repo);
      expect(await c.read(activePregnancyProvider.future), isNull);

      await c
          .read(activePregnancyProvider.notifier)
          .create(lmpDate: DateTime(2026, 6, 1));

      expect(repo.lastLmpDate, DateTime(2026, 6, 1));
      expect(repo.lastDoctorDueDate, isNull);
      final p = c.read(activePregnancyProvider).value;
      expect(p?.status, PregnancyStatus.active);
      expect(p?.lmpDate, DateTime(2026, 6, 1));
    },
  );

  test('create çakışmada nazik mesaj verir', () async {
    final repo = FakePregnancyRepository(active: aktif());
    final c = make(repo);
    await c.read(activePregnancyProvider.future);

    await c
        .read(activePregnancyProvider.notifier)
        .create(doctorDueDate: DateTime(2027, 3, 8));

    final state = c.read(activePregnancyProvider);
    expect(state.hasError, isTrue);
    expect(state.error, isA<ConflictFailure>());
    expect(userMessageOf(state.error!), 'Zaten aktif bir gebelik kaydın var.');
  });

  test('updateDates kaydeder ve yeniden okunan değeri tutar', () async {
    final repo = FakePregnancyRepository(active: aktif());
    final c = make(repo);
    await c.read(activePregnancyProvider.future);

    await c
        .read(activePregnancyProvider.notifier)
        .updateDates(
          lmpDate: DateTime(2026, 6, 8),
          doctorDueDate: DateTime(2027, 3, 10),
        );

    expect(repo.updateCalls, 1);
    final p = c.read(activePregnancyProvider).value;
    expect(p?.lmpDate, DateTime(2026, 6, 8));
    expect(p?.doctorDueDate, DateTime(2027, 3, 10));
  });

  test('end sonrası aktif gebelik kalmaz', () async {
    final repo = FakePregnancyRepository(active: aktif());
    final c = make(repo);
    await c.read(activePregnancyProvider.future);

    await c
        .read(activePregnancyProvider.notifier)
        .end(status: PregnancyStatus.completed, endedOn: DateTime(2027, 3, 1));

    expect(repo.lastEndStatus, PregnancyStatus.completed);
    expect(repo.lastEndedOn, DateTime(2027, 3, 1));
    expect(c.read(activePregnancyProvider).value, isNull);
  });

  test('aktif gebelik yokken updateDates ve end hiçbir şey yapmaz', () async {
    final repo = FakePregnancyRepository();
    final c = make(repo);
    await c.read(activePregnancyProvider.future);
    final n = c.read(activePregnancyProvider.notifier);

    await n.updateDates(lmpDate: DateTime(2026, 6, 1));
    await n.end(status: PregnancyStatus.ended, endedOn: DateTime(2026, 9, 1));

    expect(repo.updateCalls, 0);
    expect(repo.endCalls, 0);
  });

  test('okuma hatası state\'e AsyncError olarak yansır', () async {
    final repo = FakePregnancyRepository()
      ..errorToThrow = const NetworkFailure();
    final c = make(repo);
    await expectLater(
      c.read(activePregnancyProvider.future),
      throwsA(isA<NetworkFailure>()),
    );
  });

  test(
    'currentUserId değişince yeniden yüklenir; eski kullanıcının verisi kalmaz',
    () async {
      final repo = FakePregnancyRepository(active: aktif());
      final c = make(repo);
      expect((await c.read(activePregnancyProvider.future))?.id, 'p1');

      repo.active = null;
      c.read(_testUserProvider.notifier).set('user-b');
      expect(await c.read(activePregnancyProvider.future), isNull);
      expect(repo.fetchCalls, 2);
    },
  );
}
