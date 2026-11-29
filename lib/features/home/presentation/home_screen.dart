import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/icon_badge.dart';
import '../../../app/theme.dart';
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
import '../../tools/presentation/contact_call_button.dart';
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
          color: AppColors.butter,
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
            color: AppColors.butter,
            onTap: () => context.go('/randevular/${next.id}'),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const IconBadge(icon: Icons.event_outlined),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Yaklaşan randevun'),
                      const SizedBox(height: 4),
                      Text(
                        next.title,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(formatAppointmentAt(next.scheduledAt)),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
      checklistSection: AsyncValueView<({int done, int total})>(
        value: checklistProgress,
        onRetry: () => ref.invalidate(checklistProgressProvider),
        data: (progress) => AppCard(
          color: Theme.of(context).colorScheme.primaryContainer,
          onTap: () => context.go('/ana-sayfa/hazirlik'),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const IconBadge(icon: Icons.checklist_outlined),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Hazırlık listesi'),
                    const SizedBox(height: 4),
                    Text(
                      'Hastane çantası: ${progress.done}/${progress.total}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(100),
                      child: LinearProgressIndicator(
                        value: progress.total == 0
                            ? 0
                            : progress.done / progress.total,
                        minHeight: 8,
                        color: Theme.of(context).colorScheme.primary,
                        backgroundColor: Theme.of(context).colorScheme.surface,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      reportSection: AppCard(
        onTap: () => context.go('/ana-sayfa/rapor'),
        child: Row(
          children: [
            IconBadge(
              icon: Icons.description_outlined,
              color: Theme.of(context).colorScheme.surfaceContainerHigh,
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
      toolsSection: AppCard(
        color: Theme.of(context).colorScheme.tertiaryContainer,
        onTap: () => context.go('/ana-sayfa/araclar'),
        child: Row(
          children: [
            const IconBadge(icon: Icons.handyman_outlined),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Araçlar',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const Text('Kasılma, tekme, nefes'),
                ],
              ),
            ),
            const Icon(Icons.chevron_right),
          ],
        ),
      ),
      onOpenDangerSigns: () => context.go('/ana-sayfa/tehlike-isaretleri'),
      emergencyAction: const Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [EmergencyCallButton(), ContactCallButton()],
      ),
    );
  }
}
