import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/core/supabase/supabase_providers.dart';
import 'package:yanibasi_app/core/time/clock.dart';
import 'package:yanibasi_app/features/pregnancy/data/pregnancy_repository.dart';
import 'package:yanibasi_app/features/pregnancy/domain/pregnancy.dart';
import 'package:yanibasi_app/features/pregnancy/presentation/active_pregnancy_controller.dart';
import 'package:yanibasi_app/features/pregnancy/presentation/pregnancy_summary_provider.dart';

import '../../fake/fake_pregnancy_repository.dart';

ProviderContainer containerWith(FakePregnancyRepository fake, DateTime now) {
  final container = ProviderContainer(
    retry: (_, _) => null,
    overrides: [
      pregnancyRepositoryProvider.overrideWithValue(fake),
      currentUserIdProvider.overrideWithValue('user-a'),
      clockProvider.overrideWithValue(FixedClock(now)),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

Pregnancy active({DateTime? lmp, DateTime? due}) => Pregnancy(
  id: 'p1',
  status: PregnancyStatus.active,
  lmpDate: lmp,
  doctorDueDate: due,
);

void main() {
  test('SAT tarihinden hafta hesaplanır', () async {
    final fake = FakePregnancyRepository(
      active: active(lmp: DateTime(2026, 5, 17)),
    );
    final container = containerWith(fake, DateTime(2026, 11, 1));
    await container.read(activePregnancyProvider.future);

    final summary = container.read(pregnancySummaryProvider).value!;
    expect(summary.weeks, 24);
    expect(summary.days, 0);
    expect(summary.trimester, 2);
  });

  test('bugün değişince aynı gebelikte hafta değişir', () async {
    final fake = FakePregnancyRepository(
      active: active(lmp: DateTime(2026, 5, 17)),
    );
    final container = containerWith(fake, DateTime(2026, 11, 8));
    await container.read(activePregnancyProvider.future);

    expect(container.read(pregnancySummaryProvider).value!.weeks, 25);
  });

  test('doktor TDT si varsa onunla hesaplanır', () async {
    final fake = FakePregnancyRepository(
      active: active(due: DateTime(2026, 11, 1)),
    );
    final container = containerWith(fake, DateTime(2026, 11, 1));
    await container.read(activePregnancyProvider.future);

    final summary = container.read(pregnancySummaryProvider).value!;
    expect(summary.weeks, 40);
    expect(summary.days, 0);
  });

  test('aktif gebelik yoksa null döner', () async {
    final container = containerWith(
      FakePregnancyRepository(),
      DateTime(2026, 11, 1),
    );
    await container.read(activePregnancyProvider.future);

    final summary = container.read(pregnancySummaryProvider);
    expect(summary.hasValue, isTrue);
    expect(summary.value, isNull);
  });

  test('yüklenirken ve hata verince durumu aktarır', () async {
    final fake = FakePregnancyRepository()..errorToThrow = Exception('x');
    final container = containerWith(fake, DateTime(2026, 11, 1));

    expect(container.read(pregnancySummaryProvider).isLoading, isTrue);
    await container
        .read(activePregnancyProvider.future)
        .then((_) {}, onError: (_) {});
    expect(container.read(pregnancySummaryProvider).hasError, isTrue);
  });
}
