import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../appointments/domain/appointment.dart';
import '../../appointments/presentation/appointment_format.dart';
import '../../appointments/presentation/appointments_providers.dart';
import '../../checklist/presentation/checklist_providers.dart';
import '../../content/data/weekly_content_source.dart';
import '../../content/domain/weekly_content.dart';
import '../../content/presentation/emergency_call_button.dart';
import '../../content/presentation/weekly_content_card.dart';
import '../../pregnancy/domain/gestational_age.dart';
import '../../pregnancy/presentation/active_pregnancy_controller.dart';
import '../../pregnancy/presentation/pregnancy_progress_card.dart';
import '../../pregnancy/presentation/pregnancy_summary_provider.dart';
import '../../profile/presentation/profile_controller.dart';
import 'home_view.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final displayName = ref.watch(profileControllerProvider).value?.displayName;
    final pregnancySummary = ref.watch(pregnancySummaryProvider);
    final age = pregnancySummary.value;
    final nextAppointment = ref.watch(nextAppointmentProvider);
    final checklistProgress = ref.watch(checklistProgressProvider);

    return HomeView(
      displayName: displayName,
      pregnancySection: AsyncValueView<GestationalAge?>(
        value: pregnancySummary,
        onRetry: () => ref.invalidate(activePregnancyProvider),
        isEmpty: (age) => age == null,
        empty: const AppCard(child: Text('Gebelik bilgilerini ekle')),
        data: (age) => PregnancyProgressCard(
          age: age!,
          onOpenWeek: () => context.go('/ana-sayfa/hafta/${age.weeks}'),
          onOpenCalendar: () => context.go('/ana-sayfa/takvim'),
        ),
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
      appointmentSection: AsyncValueView<Appointment?>(
        value: nextAppointment,
        onRetry: () => ref.invalidate(nextAppointmentProvider),
        isEmpty: (appointment) => appointment == null,
        empty: AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Yaklaşan randevun yok'),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => context.go('/randevular/yeni'),
                child: const Text('Randevu ekle'),
              ),
            ],
          ),
        ),
        data: (appointment) {
          final next = appointment!;

          return AppCard(
            onTap: () => context.go('/randevular/${next.id}'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Yaklaşan randevun'),
                const SizedBox(height: 8),
                Text(
                  next.title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(formatAppointmentAt(next.scheduledAt)),
              ],
            ),
          );
        },
      ),
      checklistSection: AsyncValueView<({int done, int total})>(
        value: checklistProgress,
        onRetry: () => ref.invalidate(checklistProgressProvider),
        data: (progress) => AppCard(
          onTap: () => context.go('/ana-sayfa/hazirlik'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Hazırlık listesi'),
              const SizedBox(height: 8),
              Text(
                'Hastane çantası: ${progress.done}/${progress.total}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ),
        ),
      ),
      reportSection: AppCard(
        onTap: () => context.go('/ana-sayfa/rapor'),
        child: Row(
          children: [
            Icon(
              Icons.description_outlined,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Doktor için rapor',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            const Icon(Icons.chevron_right),
          ],
        ),
      ),
      onOpenDangerSigns: () => context.go('/ana-sayfa/tehlike-isaretleri'),
      emergencyAction: const EmergencyCallButton(),
    );
  }
}
