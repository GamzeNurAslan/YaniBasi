import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/async_value_view.dart';
import '../../appointments/domain/appointment.dart';
import '../../appointments/presentation/appointments_providers.dart';
import '../domain/gestational_age.dart';
import 'active_pregnancy_controller.dart';
import 'pregnancy_calendar_view.dart';
import 'pregnancy_summary_provider.dart';

class PregnancyCalendarScreen extends ConsumerWidget {
  const PregnancyCalendarScreen({super.key});

  /// Randevunun gebelik haftası (başlangıçtan tamamlanan hafta, 1'den az değil).
  static int weekOf(DateTime at, DateTime start) {
    final day = DateTime(at.year, at.month, at.day);
    return (day.difference(start).inDays ~/ 7).clamp(1, 42);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Randevular yüklenemezse takvim yine açılır; nokta ve "Sırada" boş kalır.
    final appointments = [
      for (final a
          in ref.watch(upcomingAppointmentsProvider).value ??
              const <Appointment>[])
        if (a.status == AppointmentStatus.planned) a,
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Gebelik takvimi')),
      body: AsyncValueView<GestationalAge?>(
        value: ref.watch(pregnancySummaryProvider),
        onRetry: () => ref.invalidate(activePregnancyProvider),
        data: (age) {
          final start = age?.pregnancyStart;
          return PregnancyCalendarView(
            currentWeek: age?.weeks ?? 0,
            currentDays: age?.days,
            start: start,
            edd: age?.edd,
            appointmentWeeks: start == null
                ? const {}
                : {for (final a in appointments) weekOf(a.scheduledAt, start)},
            upcoming: start == null
                ? const []
                : [
                    for (final a in appointments.take(3))
                      (
                        week: weekOf(a.scheduledAt, start),
                        title: a.title,
                        at: a.scheduledAt,
                      ),
                  ],
            onOpenWeek: (week) => context.push('/ana-sayfa/hafta/$week'),
          );
        },
      ),
    );
  }
}
