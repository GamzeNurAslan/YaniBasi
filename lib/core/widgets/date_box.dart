import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:yanibasi_app/app/theme.dart';
import 'package:yanibasi_app/core/widgets/eyebrow.dart';

/// Tarih kutusu: ay kısaltması (kil, büyük harf), gün (Fraunces), gün adı.
/// `dim` geçmiş tarihler için (ay `muted`). `compact` gün adını gizler.
/// `DateFormat('tr_TR')` için `initializeDateFormatting('tr_TR')` gerekir.
class DateBox extends StatelessWidget {
  const DateBox({
    super.key,
    required this.date,
    this.dim = false,
    this.compact = false,
  });

  final DateTime date;
  final bool dim;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final month = trUpper(DateFormat('MMM', 'tr_TR').format(date));
    final weekday = DateFormat('E', 'tr_TR').format(date);
    return Container(
      width: 56,
      padding: EdgeInsets.symmetric(vertical: compact ? 6 : 8),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.stone),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            month,
            style: theme.labelSmall?.copyWith(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: dim ? AppColors.muted : AppColors.clay,
            ),
          ),
          Text(
            '${date.day}',
            style: theme.headlineMedium?.copyWith(
              fontSize: 26,
              height: 1.15,
              letterSpacing: 0,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          if (!compact)
            Text(weekday, style: theme.labelSmall?.copyWith(fontSize: 11)),
        ],
      ),
    );
  }
}
