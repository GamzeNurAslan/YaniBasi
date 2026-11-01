import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/dates/calendar_date.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../../../core/time/clock.dart';
import '../../pregnancy/domain/gestational_age.dart';
import '../../pregnancy/presentation/active_pregnancy_controller.dart';
import '../data/measurement_repository.dart';
import '../domain/measurement.dart';
import '../domain/measurement_series.dart';
import 'measurement_filter.dart';

/// Filtreye göre ölçümler, en yeni önce. Aktif gebelik yoksa boş liste.
final measurementsProvider = FutureProvider.autoDispose
    .family<List<Measurement>, MeasurementFilter>((ref, filter) async {
      ref.watch(currentUserIdProvider);
      final pregnancy = await ref.watch(activePregnancyProvider.future);
      if (pregnancy == null) return const [];

      final now = ref.read(clockProvider).now();
      final age = calculateGestationalAge(
        lmpDate: pregnancy.lmpDate,
        doctorDueDate: pregnancy.doctorDueDate,
        today: CalendarDate.dateOnly(now),
      );
      final bounds = rangeBounds(
        filter.range,
        now: now,
        // Gebelik başlangıcı = TDT − 280 gün (data-model §6).
        pregnancyStart: CalendarDate.addDays(age.edd, -280),
      );
      return ref
          .watch(measurementRepositoryProvider)
          .list(type: filter.type, from: bounds.from, to: bounds.to);
    });

/// Tek ölçüm (`/takip/:id`); yoksa `null`.
final measurementProvider = FutureProvider.autoDispose
    .family<Measurement?, String>((ref, id) {
      ref.watch(currentUserIdProvider);
      return ref.watch(measurementRepositoryProvider).fetch(id);
    });
