import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/dates/calendar_date.dart';
import '../../../core/errors/app_failure.dart';
import '../../../core/storage/local_store.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../../../core/time/clock.dart';
import '../../measurements/data/measurement_repository.dart';
import '../../measurements/domain/measurement_type.dart';
import '../../measurements/presentation/measurements_controller.dart';
import '../../pregnancy/domain/gestational_age.dart';
import '../../pregnancy/presentation/active_pregnancy_controller.dart';
import '../../health_alert/domain/heart_rate_alert.dart';
import '../../health_alert/presentation/heart_rate_alert_providers.dart';
import '../data/health_connect_data_source.dart';
import '../domain/health_import.dart';
import '../domain/health_reading.dart';
import 'connected_sources_providers.dart';

class HealthImportState {
  const HealthImportState({
    this.status = HealthImportStatus.idle,
    this.isBusy = false,
    this.readings = const [],
    this.importedCount = 0,
    this.skippedCount = 0,
    this.error,
  });

  final HealthImportStatus status;
  final bool isBusy;
  final List<HealthReading> readings;
  final int importedCount;

  /// Eklerken zaten var olduğu anlaşılanlar (başka cihazdan aktarılmış gibi).
  final int skippedCount;
  final Object? error;
}

/// Health Connect okuma → kullanıcı seçimi → mevcut ölçüm tablosuna yazma.
/// Kullanıcı onaylamadan hiçbir şey kaydedilmez; arka plan okuması yok.
class HealthImportController extends Notifier<HealthImportState> {
  int _generation = 0;

  @override
  HealthImportState build() {
    // Kullanıcı değişince önceki kullanıcının verisi atılır.
    ref.watch(currentUserIdProvider);
    _generation++;
    return const HealthImportState();
  }

  /// Ekran kapandıysa veya kullanıcı değiştiyse süren işlem durur.
  bool _alive(int generation) => ref.mounted && generation == _generation;

  Future<void> scan() async {
    if (state.isBusy) return;
    final generation = _generation;
    final source = ref.read(healthConnectDataSourceProvider);
    final repo = ref.read(measurementRepositoryProvider);
    final now = ref.read(clockProvider).now();
    state = const HealthImportState(isBusy: true);
    try {
      final pregnancy = await ref.read(activePregnancyProvider.future);
      if (!_alive(generation)) return;
      if (pregnancy == null) throw const ValidationFailure();

      if (!await source.isAvailable()) {
        if (!_alive(generation)) return;
        state = const HealthImportState(status: HealthImportStatus.unavailable);
        return;
      }
      if (!_alive(generation)) return;
      if (!await source.ensurePermissions()) {
        if (!_alive(generation)) return;
        state = const HealthImportState(status: HealthImportStatus.denied);
        return;
      }
      if (!_alive(generation)) return;

      final age = calculateGestationalAge(
        lmpDate: pregnancy.lmpDate,
        doctorDueDate: pregnancy.doctorDueDate,
        today: CalendarDate.dateOnly(now),
      );
      final from = healthImportFrom(
        now: now,
        pregnancyStart: CalendarDate.addDays(age.edd, -280),
      );
      final points = await source.readPoints(from: from, to: now);
      if (!_alive(generation)) return;
      // YT12: "Son okuma" (yalnızca an; değer saklanmaz).
      try {
        await ref
            .read(localStoreProvider)
            .write(
              healthLastReadKey(ref.read(currentUserIdProvider)),
              now.toUtc().toIso8601String(),
            );
        ref.invalidate(healthLastReadProvider);
        // YT-S3: "Şimdi oku" sonrası uyarı kuralı da değerlendirilir.
        unawaited(
          ref
              .read(heartRateAlertCheckerProvider)
              .check()
              .catchError((_) => AlertDecision.inactive),
        );
      } catch (_) {
        // Yerel yazılamazsa aktarım sürer.
      }
      final imported = await repo.importedExternalIds(from: from);
      if (!_alive(generation)) return;
      state = HealthImportState(
        status: HealthImportStatus.ready,
        readings: [
          for (final r in buildHealthReadings(
            points: points,
            from: from,
            now: now,
          ))
            imported.contains(r.externalId) ? r.markImported() : r,
        ],
      );
    } catch (e) {
      if (_alive(generation)) state = HealthImportState(error: e);
    }
  }

  /// Seçilenleri tek tek yazar. Kan şekerinde [glucoseContexts] zorunludur
  /// (kayıt kimliği → bağlam). Hata olursa yazılanlar "zaten eklendi" olur,
  /// kalanlar yeniden denenebilir.
  Future<void> import(
    List<HealthReading> selected, {
    Map<String, GlucoseContext> glucoseContexts = const {},
  }) async {
    if (state.isBusy || state.status != HealthImportStatus.ready) return;
    final generation = _generation;
    final repo = ref.read(measurementRepositoryProvider);
    final todo = [
      for (final r in selected)
        if (r.selectable &&
            (r.type != MeasurementType.bloodGlucose ||
                glucoseContexts.containsKey(r.externalId)))
          r,
    ];
    if (todo.isEmpty) return;
    var readings = state.readings;
    var imported = state.importedCount;
    var skipped = state.skippedCount;
    state = HealthImportState(
      status: HealthImportStatus.ready,
      isBusy: true,
      readings: readings,
      importedCount: imported,
      skippedCount: skipped,
    );
    Object? error;
    try {
      final pregnancy = await ref.read(activePregnancyProvider.future);
      if (!_alive(generation)) return;
      if (pregnancy == null) throw const ValidationFailure();
      for (final reading in todo) {
        final added = await repo.importFromHealthConnect(
          pregnancyId: pregnancy.id,
          input: reading.toInput(
            glucoseContext: glucoseContexts[reading.externalId],
          ),
          externalId: reading.externalId,
        );
        if (!_alive(generation)) return;
        added ? imported++ : skipped++;
        readings = [
          for (final r in readings)
            r.externalId == reading.externalId ? r.markImported() : r,
        ];
      }
    } catch (e) {
      error = e;
    }
    if (!_alive(generation)) return;
    state = HealthImportState(
      status: error == null
          ? HealthImportStatus.done
          : HealthImportStatus.ready,
      readings: readings,
      importedCount: imported,
      skippedCount: skipped,
      error: error,
    );
    ref.invalidate(measurementsProvider);
  }
}

final healthImportControllerProvider =
    NotifierProvider.autoDispose<HealthImportController, HealthImportState>(
      HealthImportController.new,
    );
