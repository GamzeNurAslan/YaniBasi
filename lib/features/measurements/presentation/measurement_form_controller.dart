import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_failure.dart';
import '../../pregnancy/presentation/active_pregnancy_controller.dart';
import '../data/measurement_repository.dart';
import '../domain/measurement_input.dart';
import 'measurements_controller.dart';

/// Ölçüm ekleme, düzenleme ve silme. Durum yalnızca işlemin sonucudur
/// (yükleniyor / hata); veri `measurementsProvider`'dadır.
class MeasurementFormController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  /// `id` yoksa aktif gebeliğe yeni kayıt, varsa güncelleme.
  Future<void> save({String? id, required MeasurementInput input}) {
    final repo = ref.read(measurementRepositoryProvider);
    return _run(() async {
      if (id != null) {
        await repo.update(id: id, input: input);
        return;
      }
      final pregnancy = await ref.read(activePregnancyProvider.future);
      // Rotalar aktif gebelik olmadan /takip'i açmaz; yine de sessiz geçme.
      if (pregnancy == null) throw const ValidationFailure();
      await repo.create(pregnancyId: pregnancy.id, input: input);
    });
  }

  Future<void> delete(String id) {
    final repo = ref.read(measurementRepositoryProvider);
    return _run(() => repo.delete(id));
  }

  Future<void> _run(Future<void> Function() body) async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard(body);
    if (!ref.mounted) return;
    state = result;
    if (!result.hasError) {
      ref.invalidate(measurementsProvider);
      ref.invalidate(measurementProvider);
    }
  }
}

final measurementFormControllerProvider =
    AsyncNotifierProvider<MeasurementFormController, void>(
      MeasurementFormController.new,
    );
