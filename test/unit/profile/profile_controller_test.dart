import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/core/errors/app_failure.dart';
import 'package:yanibasi_app/core/supabase/supabase_providers.dart';
import 'package:yanibasi_app/core/time/clock.dart';
import 'package:yanibasi_app/features/profile/data/profile_repository.dart';
import 'package:yanibasi_app/features/profile/domain/profile.dart';
import 'package:yanibasi_app/features/profile/presentation/profile_controller.dart';

import '../../fake/fake_profile_repository.dart';

ProviderContainer make(FakeProfileRepository repo, {String? userId = 'u1'}) {
  final container = ProviderContainer(
    overrides: [
      profileRepositoryProvider.overrideWithValue(repo),
      currentUserIdProvider.overrideWithValue(userId),
      clockProvider.overrideWithValue(FixedClock(DateTime.utc(2026, 10, 26))),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  test('oturum yoksa profil null ve repository çağrılmaz', () async {
    final repo = FakeProfileRepository();
    final c = make(repo, userId: null);
    expect(await c.read(profileControllerProvider.future), isNull);
    expect(repo.fetchCalls, 0);
  });

  test('oturum varsa profili okur', () async {
    final repo = FakeProfileRepository(
      profile: const Profile(id: 'u1', displayName: 'Ayşe'),
    );
    final c = make(repo);
    final p = await c.read(profileControllerProvider.future);
    expect(p?.displayName, 'Ayşe');
  });

  test('updateDisplayName kaydeder ve yeniden okunan değeri tutar', () async {
    final repo = FakeProfileRepository(
      profile: const Profile(id: 'u1', displayName: 'Ayşe'),
    );
    final c = make(repo);
    await c.read(profileControllerProvider.future);
    await c
        .read(profileControllerProvider.notifier)
        .updateDisplayName(' Zeynep ');
    expect(repo.lastName, 'Zeynep');
    expect(repo.fetchCalls, 2);
    expect(c.read(profileControllerProvider).value?.displayName, 'Zeynep');
  });

  test('recordConsent saati clockProvider üzerinden alır', () async {
    final repo = FakeProfileRepository(profile: const Profile(id: 'u1'));
    final c = make(repo);
    await c.read(profileControllerProvider.future);
    await c
        .read(profileControllerProvider.notifier)
        .recordConsent('2026-10-v1');
    expect(repo.lastConsentAt, DateTime.utc(2026, 10, 26));
    expect(repo.lastConsentVersion, '2026-10-v1');
    expect(
      c.read(profileControllerProvider).value!.hasConsentFor('2026-10-v1'),
      isTrue,
    );
  });

  test('withdrawConsent rızayı temizler', () async {
    final repo = FakeProfileRepository(
      profile: Profile(
        id: 'u1',
        healthDataConsentAt: DateTime(2026, 10, 20),
        consentVersion: '2026-10-v1',
      ),
    );
    final c = make(repo);
    await c.read(profileControllerProvider.future);
    await c.read(profileControllerProvider.notifier).withdrawConsent();
    expect(
      c.read(profileControllerProvider).value!.hasConsentFor('2026-10-v1'),
      isFalse,
    );
  });

  test('yazma hatası çağırana ulaşır, eski veri korunur', () async {
    final repo = FakeProfileRepository(
      profile: const Profile(id: 'u1', displayName: 'Ayşe'),
    );
    final c = make(repo);
    await c.read(profileControllerProvider.future);
    repo.errorToThrow = const NetworkFailure();
    await expectLater(
      c.read(profileControllerProvider.notifier).updateDisplayName('Z'),
      throwsA(isA<NetworkFailure>()),
    );
    expect(c.read(profileControllerProvider).value?.displayName, 'Ayşe');
  });
}
