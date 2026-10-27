import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/async_value_view.dart';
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

    return HomeView(
      displayName: displayName,
      pregnancySection: AsyncValueView<GestationalAge?>(
        value: ref.watch(pregnancySummaryProvider),
        onRetry: () => ref.invalidate(activePregnancyProvider),
        isEmpty: (age) => age == null,
        empty: const AppCard(child: Text('Gebelik bilgilerini ekle')),
        data: (age) => PregnancyProgressCard(
          age: age!,
          onOpenWeek: () =>
              context.go('/ana-sayfa/hafta/${age.weeks.clamp(0, 42)}'),
          onOpenCalendar: () => context.go('/ana-sayfa/takvim'),
        ),
      ),
    );
  }
}
