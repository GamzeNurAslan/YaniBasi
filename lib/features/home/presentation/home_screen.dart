import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/time/clock.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../appointments/domain/appointment.dart';
import '../../appointments/presentation/appointments_providers.dart';
import '../../content/data/weekly_content_source.dart';
import '../../content/domain/weekly_content.dart';
import '../../content/presentation/weekly_content_card.dart';
import '../../pregnancy/domain/gestational_age.dart';
import '../../pregnancy/presentation/active_pregnancy_controller.dart';
import '../../pregnancy/presentation/pregnancy_progress_card.dart';
import '../../pregnancy/presentation/pregnancy_summary_provider.dart';
import '../../profile/presentation/profile_controller.dart';
import 'home_view.dart';
import 'next_appointment_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final displayName = ref.watch(profileControllerProvider).value?.displayName;
    final pregnancySummary = ref.watch(pregnancySummaryProvider);
    final age = pregnancySummary.value;
    final nextAppointment = ref.watch(nextAppointmentProvider);
    final now = ref.watch(clockProvider).now();

    return HomeView(
      now: now,
      displayName: displayName,
      onOpenProfile: () => context.go('/profil'),
      pregnancySection: AsyncValueView<GestationalAge?>(
        value: pregnancySummary,
        onRetry: () => ref.invalidate(activePregnancyProvider),
        isEmpty: (age) => age == null,
        empty: const AppCard(child: Text('Gebelik bilgilerini ekle')),
        data: (age) => PregnancyProgressCard(
          age: age!,
          onOpenCalendar: () => context.go('/ana-sayfa/takvim'),
        ),
      ),
      appointmentSection: AsyncValueView<Appointment?>(
        value: nextAppointment,
        onRetry: () => ref.invalidate(nextAppointmentProvider),
        isEmpty: (appointment) => appointment == null,
        empty: NoAppointmentCard(onAdd: () => context.go('/randevular/yeni')),
        data: (appointment) {
          final next = appointment!;
          return NextAppointmentCard(
            title: next.title,
            scheduledAt: next.scheduledAt,
            now: now,
            onTap: () => context.go('/randevular/${next.id}'),
          );
        },
      ),
      weeklyContentSection: age == null
          ? null
          : AsyncValueView<WeeklyContentFile>(
              value: ref.watch(weeklyContentProvider),
              onRetry: () => ref.invalidate(weeklyContentProvider),
              data: (file) => WeeklyContentCard(
                week: age.weeks,
                content: file.publishedWeek(age.weeks),
                onOpen: () => context.go('/ana-sayfa/hafta/${age.weeks}'),
              ),
            ),
      // Ölçüm formu tür parametresi almıyor: Kilo ve Tansiyon formu açar,
      // türü kullanıcı seçer.
      onAddWeight: () => context.go('/takip/yeni'),
      onAddPressure: () => context.go('/takip/yeni'),
      onAddSymptom: () => context.go('/takip/belirti/yeni'),
      onAddQuestion: () {
        final id = nextAppointment.value?.id;
        context.go(id == null ? '/randevular/yeni' : '/randevular/$id');
      },
    );
  }
}
