import 'package:flutter/material.dart';

import '../../../app/theme.dart';

/// 1–40. haftaları trimester başlıklarıyla 5 sütunlu ızgarada gösterir.
/// Trimester sınırları `GestationalAge.trimester` ile aynıdır (1–13, 14–27, 28–40).
class PregnancyCalendarView extends StatelessWidget {
  const PregnancyCalendarView({
    super.key,
    required this.currentWeek,
    required this.onOpenWeek,
  });

  /// Tamamlanan hafta (ana sayfa kartındaki sayı). 1–40 dışındaysa vurgu yok.
  final int currentWeek;
  final void Function(int week) onOpenWeek;

  static const _trimesters = [(1, 13), (14, 27), (28, 40)];
  static const _trimesterColors = [
    AppColors.butter,
    AppColors.aqua,
    AppColors.peach,
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        for (var i = 0; i < _trimesters.length; i++) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: _trimesterColors[i],
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${i + 1}. trimester',
                  style: theme.textTheme.titleMedium,
                ),
              ),
            ),
          ),
          GridView.count(
            crossAxisCount: 7,
            mainAxisSpacing: 6,
            crossAxisSpacing: 6,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              for (var w = _trimesters[i].$1; w <= _trimesters[i].$2; w++)
                _WeekTile(
                  week: w,
                  isCurrent: w == currentWeek,
                  isPast: w < currentWeek,
                  onTap: () => onOpenWeek(w),
                ),
            ],
          ),
          const SizedBox(height: 24),
        ],
      ],
    );
  }
}

class _WeekTile extends StatelessWidget {
  const _WeekTile({
    required this.week,
    required this.isCurrent,
    required this.isPast,
    required this.onTap,
  });

  final int week;
  final bool isCurrent;
  final bool isPast;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final background = isCurrent
        ? AppColors.primary
        : isPast
        ? AppColors.seafoam
        : AppColors.white;
    final foreground = isCurrent
        ? AppColors.white
        : isPast
        ? AppColors.primaryDark
        : AppColors.ink;

    return Semantics(
      label: isCurrent ? '$week. hafta, Bu hafta' : '$week. hafta',
      button: true,
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: background,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: week == 40
                ? AppColors.clay
                : isCurrent
                ? AppColors.primary
                : isPast
                ? AppColors.seafoam
                : AppColors.stone,
            width: week == 40 ? 1.5 : 1,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Center(
            child: Text(
              '$week',
              style: TextStyle(
                color: foreground,
                fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
