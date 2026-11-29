import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/info_banner.dart';
import '../domain/local_models.dart';

/// Günlük su sayacı. Hedef senin seçimindir; tıbbi bir öneri değildir.
class WaterView extends StatelessWidget {
  const WaterView({
    super.key,
    required this.count,
    required this.goal,
    required this.onAdd,
    required this.onGoalChanged,
  });

  final int count;
  final int goal;

  /// +1 ya da -1 bardak.
  final void Function(int delta) onAdd;
  final void Function(int goal) onGoalChanged;

  static const note =
      'Hedef senin seçimindir, tıbbi bir öneri değildir. Ne kadar su '
      'içmen gerektiğini doktoruna sor.';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progress = (count / goal).clamp(0.0, 1.0).toDouble();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          AppCard(
            color: AppColors.aqua,
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Text('Bugün', style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                Text(
                  '$count / $goal bardak',
                  style: theme.textTheme.headlineMedium?.copyWith(fontSize: 36),
                ),
                const SizedBox(height: 16),
                TweenAnimationBuilder<double>(
                  tween: Tween(end: progress),
                  duration: const Duration(milliseconds: 400),
                  curve: Curves.easeOut,
                  builder: (context, value, _) => ClipRRect(
                    borderRadius: BorderRadius.circular(100),
                    child: LinearProgressIndicator(
                      value: value,
                      minHeight: 12,
                      backgroundColor: theme.colorScheme.surface,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: AppButton(
                    label: 'Bir bardak ekle',
                    onPressed: () => onAdd(1),
                  ),
                ),
                const SizedBox(height: 8),
                AppButton(
                  label: 'Bir bardak geri al',
                  variant: AppButtonVariant.text,
                  onPressed: count > 0 ? () => onAdd(-1) : null,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          AppCard(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Günlük hedef',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  tooltip: 'Hedefi azalt',
                  onPressed: goal > WaterState.minGoal
                      ? () => onGoalChanged(goal - 1)
                      : null,
                  icon: const Icon(Icons.remove_circle_outline),
                ),
                Text('$goal', style: theme.textTheme.titleLarge),
                IconButton(
                  tooltip: 'Hedefi artır',
                  onPressed: goal < WaterState.maxGoal
                      ? () => onGoalChanged(goal + 1)
                      : null,
                  icon: const Icon(Icons.add_circle_outline),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const InfoBanner(text: WaterView.note),
        ],
      ),
    );
  }
}
