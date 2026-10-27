import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/async_value_view.dart';
import '../domain/gestational_age.dart';
import 'active_pregnancy_controller.dart';
import 'pregnancy_calendar_view.dart';
import 'pregnancy_summary_provider.dart';

class PregnancyCalendarScreen extends ConsumerWidget {
  const PregnancyCalendarScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Gebelik takvimi')),
      body: AsyncValueView<GestationalAge?>(
        value: ref.watch(pregnancySummaryProvider),
        onRetry: () => ref.invalidate(activePregnancyProvider),
        data: (age) => PregnancyCalendarView(
          currentWeek: age?.weeks ?? 0,
          onOpenWeek: (week) => context.push('/ana-sayfa/hafta/$week'),
        ),
      ),
    );
  }
}
