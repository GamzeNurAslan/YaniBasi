import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../../pregnancy/presentation/active_pregnancy_controller.dart';
import '../data/symptom_repository.dart';
import '../domain/symptom_input.dart';
import '../domain/symptom_log.dart';

/// Belirti günlüğü, en yeni önce.
final symptomsProvider = FutureProvider.autoDispose<List<SymptomLog>>((ref) {
  ref.watch(currentUserIdProvider);
  return ref.watch(symptomRepositoryProvider).list();
});

/// Belirti ekleme ve silme. Durum yalnızca işlemin sonucudur
/// (yükleniyor / hata); veri `symptomsProvider`'dadır.
class SymptomActionsController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  /// Aktif gebeliğe yeni kayıt.
  Future<void> create(SymptomInput input) {
    final repo = ref.read(symptomRepositoryProvider);
    return _run(() async {
      final pregnancy = await ref.read(activePregnancyProvider.future);
      // Rotalar aktif gebelik olmadan /takip'i açmaz; yine de sessiz geçme.
      if (pregnancy == null) throw const ValidationFailure();
      await repo.create(pregnancyId: pregnancy.id, input: input);
    });
  }

  Future<void> delete(String id) {
    final repo = ref.read(symptomRepositoryProvider);
    return _run(() => repo.delete(id));
  }

  Future<void> _run(Future<void> Function() body) async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard(body);
    if (!ref.mounted) return;
    state = result;
    if (!result.hasError) ref.invalidate(symptomsProvider);
  }
}

final symptomActionsControllerProvider =
    AsyncNotifierProvider<SymptomActionsController, void>(
      SymptomActionsController.new,
    );
