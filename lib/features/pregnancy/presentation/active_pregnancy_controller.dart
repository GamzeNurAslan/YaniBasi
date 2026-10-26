import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/supabase/supabase_providers.dart';
import '../data/pregnancy_repository.dart';
import '../domain/pregnancy.dart';

class ActivePregnancyController extends AsyncNotifier<Pregnancy?> {
  @override
  FutureOr<Pregnancy?> build() {
    // Kullanıcı değişince bu sağlayıcı yeniden kurulur: önceki kullanıcının verisi kalmaz.
    final userId = ref.watch(currentUserIdProvider);
    if (userId == null) return null;
    return ref.watch(pregnancyRepositoryProvider).fetchActive();
  }

  Future<void> create({DateTime? lmpDate, DateTime? doctorDueDate}) {
    final repo = ref.read(pregnancyRepositoryProvider);
    return _run(() async {
      await repo.create(lmpDate: lmpDate, doctorDueDate: doctorDueDate);
      return repo.fetchActive();
    });
  }

  Future<void> updateDates({DateTime? lmpDate, DateTime? doctorDueDate}) {
    final repo = ref.read(pregnancyRepositoryProvider);
    final id = state.value?.id;
    if (id == null) return Future.value();
    return _run(() async {
      await repo.updateDates(
        id: id,
        lmpDate: lmpDate,
        doctorDueDate: doctorDueDate,
      );
      return repo.fetchActive();
    });
  }

  Future<void> end({
    required PregnancyStatus status,
    required DateTime endedOn,
  }) {
    final repo = ref.read(pregnancyRepositoryProvider);
    final id = state.value?.id;
    if (id == null) return Future.value();
    return _run(() async {
      await repo.end(id: id, status: status, endedOn: endedOn);
      return repo.fetchActive();
    });
  }

  Future<void> _run(Future<Pregnancy?> Function() body) async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard(body);
    if (!ref.mounted) return;
    state = result;
  }
}

final activePregnancyProvider =
    AsyncNotifierProvider<ActivePregnancyController, Pregnancy?>(
      ActivePregnancyController.new,
    );
