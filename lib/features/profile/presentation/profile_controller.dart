import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/supabase/supabase_providers.dart';
import '../../../core/time/clock.dart';
import '../data/profile_repository.dart';
import '../domain/profile.dart';

class ProfileController extends AsyncNotifier<Profile?> {
  @override
  FutureOr<Profile?> build() {
    final userId = ref.watch(currentUserIdProvider);
    if (userId == null) return null;
    return ref.read(profileRepositoryProvider).fetchMine();
  }

  Future<void> updateDisplayName(String name) async {
    final repo = ref.read(profileRepositoryProvider);
    await repo.updateDisplayName(name);
    state = AsyncData(await repo.fetchMine());
  }

  Future<void> recordConsent(String version) async {
    final repo = ref.read(profileRepositoryProvider);
    await repo.recordConsent(
      version: version,
      at: ref.read(clockProvider).now(),
    );
    state = AsyncData(await repo.fetchMine());
  }

  Future<void> withdrawConsent() async {
    final repo = ref.read(profileRepositoryProvider);
    await repo.withdrawConsent();
    state = AsyncData(await repo.fetchMine());
  }
}

final profileControllerProvider =
    AsyncNotifierProvider<ProfileController, Profile?>(ProfileController.new);
