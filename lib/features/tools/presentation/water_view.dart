import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/disclaimer_text.dart';
import '../domain/local_models.dart';

/// Günlük su sayacı. Hedef senin seçimindir; tıbbi bir öneri değildir.
///
/// Yeni tasarım (PNG 34, su kartı): gök kart, büyük serif sayı, bardak
/// simgeleri, "Bir bardak ekle" + geri al. Hatırlatıcı bölümü YT10'da.
class WaterView extends StatelessWidget {
  const WaterView({
    super.key,
    required this.count,
    required this.goal,
    required this.onAdd,
    required this.onGoalChanged,
    this.waterReminder,
    this.extra = const [],
  });

  final int count;
  final int goal;

  /// +1 ya da -1 bardak.
  final void Function(int delta) onAdd;
  final void Function(int goal) onGoalChanged;

  /// Su kartının altında hatırlatma anahtarı ve satırları (YT10).
  final Widget? waterReminder;

  /// Su kartından sonra (vitamin kartı, sessiz saatler; YT10).
  final List<Widget> extra;

  static const note =
      'Hedef senin seçimindir, tıbbi bir öneri değildir. Ne kadar su '
      'içmen gerektiğini doktoruna sor.';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          AppCard(
            tone: AppCardTone.sky,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const _GlassBox(filled: true, size: 40),
                    const SizedBox(width: 12),
                    Text('Su', style: theme.textTheme.titleLarge),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  '$count / $goal bardak',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontFamily: 'Fraunces',
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                Text('bugün', style: theme.textTheme.bodySmall),
                const SizedBox(height: 12),
                // Bardaklar görsel; sayı yukarıda okunur.
                ExcludeSemantics(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      // Tek satıra sığdır; çok küçülürse alt satıra geç.
                      final fit =
                          (constraints.maxWidth - 6 * (goal - 1)) / goal;
                      final size = fit.clamp(24.0, 34.0);
                      return Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          for (var i = 0; i < goal; i++)
                            _GlassBox(filled: i < count, size: size),
                        ],
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
                AppButton(
                  label: 'Bir bardak ekle',
                  icon: Icons.add,
                  onPressed: () => onAdd(1),
                ),
                const SizedBox(height: 4),
                AppButton(
                  label: 'Bir bardak geri al',
                  icon: Icons.undo,
                  variant: AppButtonVariant.text,
                  onPressed: count > 0 ? () => onAdd(-1) : null,
                ),
                if (waterReminder case final r?) ...[
                  const SizedBox(height: 8),
                  const Divider(height: 1),
                  r,
                ],
              ],
            ),
          ),
          for (final w in extra) ...[const SizedBox(height: 16), w],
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
          const DisclaimerText(WaterView.note),
        ],
      ),
    );
  }
}

/// Bardak simgesi: dolu beyaz kutu + çam ikon; boş yarı saydam + soluk ikon.
class _GlassBox extends StatelessWidget {
  const _GlassBox({required this.filled, required this.size});

  final bool filled;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: filled
            ? AppColors.white
            : AppColors.white.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(
        Icons.local_drink_outlined,
        size: size * 0.55,
        color: filled ? AppColors.primary : AppColors.muted,
      ),
    );
  }
}
