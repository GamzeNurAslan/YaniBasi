import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/dates/calendar_date.dart';
import '../../../core/time/clock.dart';
import '../../pregnancy/domain/gestational_age.dart';
import '../../pregnancy/presentation/active_pregnancy_controller.dart';
import '../domain/report_data.dart';
import 'report_options_view.dart';

/// `/ana-sayfa/rapor`: rapor kapsamını seçmek.
class ReportOptionsScreen extends ConsumerWidget {
  const ReportOptionsScreen({super.key, this.onPreview});

  /// "Önizle" seçilen seçeneklerle çağrılır (router önizlemeye gider).
  final ValueChanged<ReportOptions>? onPreview;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(clockProvider).today();
    final pregnancy = ref.watch(activePregnancyProvider).value;
    // Gebelik başlangıcı = TDT − 280 gün (data-model §6).
    final start = pregnancy == null
        ? null
        : CalendarDate.addDays(
            calculateGestationalAge(
              lmpDate: pregnancy.lmpDate,
              doctorDueDate: pregnancy.doctorDueDate,
              today: today,
            ).edd,
            -280,
          );
    return ReportOptionsView(
      today: today,
      pregnancyStart: start,
      onPreview: (options) => onPreview?.call(options),
    );
  }
}
