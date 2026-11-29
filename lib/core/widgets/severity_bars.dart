import 'package:flutter/material.dart';
import 'package:yanibasi_app/app/theme.dart';

/// 5 basamaklı şiddet çubukları. Renk ölçeği yok: dolu `deep`, boş `pebble`.
/// `semanticLabel` ekran okuyucu içindir (ör. `severityLabel(level)`).
class SeverityBars extends StatelessWidget {
  const SeverityBars({
    super.key,
    required this.level,
    this.onDark = false,
    this.semanticLabel,
  });

  final int level;
  final bool onDark;
  final String? semanticLabel;

  static const heights = [6.0, 9.0, 12.0, 15.0, 18.0];

  @override
  Widget build(BuildContext context) {
    final filled = onDark ? AppColors.white : AppColors.deep;
    final empty = onDark
        ? AppColors.white.withValues(alpha: 0.3)
        : AppColors.pebble;
    return Semantics(
      label: semanticLabel ?? 'Şiddet $level / 5',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < heights.length; i++) ...[
            if (i > 0) const SizedBox(width: 3),
            Container(
              width: 5,
              height: heights[i],
              decoration: BoxDecoration(
                color: i < level ? filled : empty,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
