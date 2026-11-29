import 'package:flutter/material.dart';
import 'package:yanibasi_app/app/theme.dart';

/// Adım çubuğu (Hesap / Rıza / Gebelik). `current` 0 tabanlıdır; çubuklar
/// `<= current` iken çam, diğerleri `stone`. Altında etiketler.
class StepProgress extends StatelessWidget {
  const StepProgress({super.key, required this.current, required this.labels});

  final int current;
  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return Semantics(
      label: 'Adım ${current + 1} / ${labels.length}: ${labels[current]}',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              for (var i = 0; i < labels.length; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                Expanded(
                  child: Container(
                    height: 4,
                    decoration: BoxDecoration(
                      color: i <= current ? AppColors.primary : AppColors.stone,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (var i = 0; i < labels.length; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    labels[i],
                    style: theme.labelSmall?.copyWith(
                      color: i == current ? AppColors.primary : AppColors.muted,
                      fontWeight: i == current
                          ? FontWeight.w600
                          : FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
