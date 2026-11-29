import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/dates/calendar_date.dart';
import '../../../core/errors/app_failure.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../../../core/time/clock.dart';
import '../../measurements/data/measurement_repository.dart';
import '../../measurements/domain/measurement_type.dart';
import '../../measurements/presentation/measurements_controller.dart';
import '../../pregnancy/domain/gestational_age.dart';
import '../../pregnancy/presentation/active_pregnancy_controller.dart';
import '../data/health_connect_data_source.dart';
import '../domain/weight_import.dart';
import '../domain/weight_import_status.dart';
import '../domain/weight_sample.dart';

class WeightImportState {
  const WeightImportState({
    this.status = WeightImportStatus.idle,
    this.isBusy = false,
    this.candidates = const [],
    this.importedCount = 0,
    this.error,
  });

  final WeightImportStatus status;
  final bool isBusy;
  final List<WeightSample> candidates;
  final int importedCount;
  final Object? error;
}

/// Kilo okuma → kullanıcı seçimi → mevcut ölçüm tablosuna yazma.
/// Kullanıcı onaylamadan hiçbir şey kaydedilmez.
class WeightImportController extends Notifier<WeightImportState> {
  int _generation = 0;

  @override
  WeightImportState build() {
    // Kullanıcı değişince önceki kullanıcının verisi atılır.
    ref.watch(currentUserIdProvider);
    _generation++;
    return const WeightImportState();
  }

  /// Ekran kapandıysa veya kullanıcı değiştiyse süren işlem durur.
  bool _alive(int generation) => ref.mounted && generation == _generation;

  Future<void> scan() async {
    if (state.isBusy) return;
    final generation = _generation;
    final source = ref.read(healthConnectDataSourceProvider);
    final repo = ref.read(measurementRepositoryProvider);
    final now = ref.read(clockProvider).now();
    state = const WeightImportState(isBusy: true);
    try {
      final pregnancy = await ref.read(activePregnancyProvider.future);
      if (!_alive(generation)) return;
      if (pregnancy == null) throw const ValidationFailure();

      if (!await source.isAvailable()) {
        if (!_alive(generation)) return;
        state = const WeightImportState(status: WeightImportStatus.unavailable);
        return;
      }
      if (!_alive(generation)) return;
      if (!await source.ensureWeightPermission()) {
        if (!_alive(generation)) return;
        state = const WeightImportState(status: WeightImportStatus.denied);
        return;
      }
      if (!_alive(generation)) return;

      final age = calculateGestationalAge(
        lmpDate: pregnancy.lmpDate,
        doctorDueDate: pregnancy.doctorDueDate,
        today: CalendarDate.dateOnly(now),
      );
      final from = weightImportFrom(
        now: now,
        pregnancyStart: CalendarDate.addDays(age.edd, -280),
      );
      final samples = await source.readWeights(from: from, to: now);
      if (!_alive(generation)) return;
      final existing = await repo.list(
        type: MeasurementType.weight,
        from: from,
        to: now,
        limit: 500,
      );
      if (!_alive(generation)) return;
      state = WeightImportState(
        status: WeightImportStatus.ready,
        candidates: weightImportCandidates(
          samples: samples,
          existing: existing,
          from: from,
          now: now,
        ),
      );
    } catch (e) {
      if (_alive(generation)) state = WeightImportState(error: e);
    }
  }

  /// Seçilenleri tek tek yazar. Hata olursa yazılanlar listeden düşer, kalanlar
  /// yeniden denenebilir.
  Future<void> import(List<WeightSample> selected) async {
    if (state.isBusy || state.status != WeightImportStatus.ready) return;
    final generation = _generation;
    final repo = ref.read(measurementRepositoryProvider);
    var remaining = state.candidates;
    final todo = [
      for (final s in selected)
        if (remaining.contains(s)) s,
    ];
    if (todo.isEmpty) return;
    var imported = state.importedCount;
    state = WeightImportState(
      status: WeightImportStatus.ready,
      isBusy: true,
      candidates: remaining,
      importedCount: imported,
    );
    Object? error;
    try {
      final pregnancy = await ref.read(activePregnancyProvider.future);
      if (!_alive(generation)) return;
      if (pregnancy == null) throw const ValidationFailure();
      for (final sample in todo) {
        await repo.create(
          pregnancyId: pregnancy.id,
          input: weightImportInput(sample),
        );
        if (!_alive(generation)) return;
        imported++;
        remaining = [
          for (final s in remaining)
            if (s != sample) s,
        ];
      }
    } catch (e) {
      error = e;
    }
    if (!_alive(generation)) return;
    state = WeightImportState(
      status: error == null
          ? WeightImportStatus.done
          : WeightImportStatus.ready,
      candidates: remaining,
      importedCount: imported,
      error: error,
    );
    ref.invalidate(measurementsProvider);
  }
}

final weightImportControllerProvider =
    NotifierProvider.autoDispose<WeightImportController, WeightImportState>(
      WeightImportController.new,
    );
