import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../pregnancy/domain/gestational_age.dart';
import '../../pregnancy/presentation/active_pregnancy_controller.dart';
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
        data: (age) => age == null
            ? const _SummaryCard(text: 'Gebelik bilgilerini ekle')
            : _SummaryCard(
                text:
                    '${age.weeks} hafta ${age.days} gün · ${age.trimester}. trimester',
              ),
      ),
    );
  }
}

// GC2.1 gebelik kartı gelince bu basit kart onunla değişecek.
class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Text(text, style: Theme.of(context).textTheme.titleLarge),
    );
  }
}
