import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/time/clock.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/eyebrow.dart';
import '../domain/appointment.dart';
import 'appointment_list_view.dart';
import 'appointment_mini_calendar.dart';
import 'appointments_providers.dart';

/// `/randevular`: yaklaşan ve geçmiş randevular. Yönlendirmeyi router
/// callback'lerle yapar.
class AppointmentsScreen extends ConsumerWidget {
  const AppointmentsScreen({super.key, this.onAdd, this.onOpen});

  final VoidCallback? onAdd;
  final void Function(String id)? onOpen;

  /// Mini takvimin ayları: "KASIM – ARALIK" ya da tek ay "KASIM".
  static String monthsLabel(DateTime today) {
    final monday = AppointmentMiniCalendar.mondayOf(today);
    final last = DateTime(monday.year, monday.month, monday.day + 13);
    final f = DateFormat('MMMM', 'tr_TR');
    return monday.month == last.month
        ? f.format(monday)
        : '${f.format(monday)} – ${f.format(last)}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void retry() {
      ref.invalidate(upcomingAppointmentsProvider);
      ref.invalidate(pastAppointmentsProvider);
    }

    final today = ref.watch(clockProvider).today();
    final next = ref.watch(nextAppointmentProvider).value;
    // "N soru hazır": en yakın randevunun henüz sorulmamış soruları.
    final questions = next == null
        ? null
        : ref.watch(appointmentQuestionsProvider(next.id)).value;
    final unasked = questions?.where((q) => !q.isAsked).length;

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Başlık yükleniyor/hata durumunda da yerinde (PNG 17, 26).
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Eyebrow(monthsLabel(today)),
                  Text(
                    'Randevular',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                ],
              ),
            ),
            Expanded(
              child: AsyncValueView<List<Appointment>>(
                value: ref.watch(upcomingAppointmentsProvider),
                onRetry: retry,
                data: (upcoming) => AsyncValueView<List<Appointment>>(
                  value: ref.watch(pastAppointmentsProvider),
                  onRetry: retry,
                  data: (past) => AppointmentListView(
                    upcoming: upcoming,
                    past: past,
                    today: today,
                    nextQuestionCount:
                        upcoming.isNotEmpty && upcoming.first.id == next?.id
                        ? unasked
                        : null,
                    onOpen: (a) => onOpen?.call(a.id),
                    onAdd: () => onAdd?.call(),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
