import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/time/clock.dart';
import '../domain/gestational_age.dart';
import 'active_pregnancy_controller.dart';

/// Aktif gebeliğin bugüne göre hesaplanan yaşı; aktif gebelik yoksa `null`.
final pregnancySummaryProvider = Provider<AsyncValue<GestationalAge?>>((ref) {
  final today = ref.watch(clockProvider).today();
  return ref
      .watch(activePregnancyProvider)
      .whenData(
        (p) => p == null
            ? null
            : calculateGestationalAge(
                lmpDate: p.lmpDate,
                doctorDueDate: p.doctorDueDate,
                today: today,
              ),
      );
});
