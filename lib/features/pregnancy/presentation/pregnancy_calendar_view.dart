import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/eyebrow.dart';

/// Takvimdeki "Sırada" satırı: bir randevu ya da tahmini doğum.
typedef CalendarUpcoming = ({int week, String title, DateTime at});

/// 1–40. haftaları trimester başlıklarıyla 7 sütunlu ızgarada gösterir.
/// Trimester sınırları `GestationalAge.trimester` ile aynıdır (1–13, 14–27, 28–40).
///
/// Yeni tasarım (PNG 10; devir-ve-kararlar §3.3-5 onaylandı): üstte özet kartı
/// (hafta + gün, ilerleme, başlangıç ve tahmini doğum), açıklama satırı,
/// randevulu haftalarda kil nokta, altta "Sırada" listesi. Özet ve liste
/// yalnızca veri verildiğinde görünür.
class PregnancyCalendarView extends StatelessWidget {
  const PregnancyCalendarView({
    super.key,
    required this.currentWeek,
    required this.onOpenWeek,
    this.currentDays,
    this.start,
    this.edd,
    this.appointmentWeeks = const {},
    this.upcoming = const [],
  });

  /// Tamamlanan hafta (ana sayfa kartındaki sayı). 1–40 dışındaysa vurgu yok.
  final int currentWeek;
  final void Function(int week) onOpenWeek;

  /// Haftanın günü (0–6); özet kartında "3 gün".
  final int? currentDays;

  /// Gebelik başlangıcı ve tahmini doğum; ikisi de varsa özet kartı görünür.
  final DateTime? start;
  final DateTime? edd;

  /// Randevusu olan haftalar (kil nokta).
  final Set<int> appointmentWeeks;

  /// Yaklaşan randevular (en yakın önce); sonuna tahmini doğum eklenir.
  final List<CalendarUpcoming> upcoming;

  static const _trimesters = [(1, 13), (14, 27), (28, 40)];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = start;
    final e = edd;
    // Biçimlendirici yalnızca tarih varken kurulur (yerel veri gerekmez).
    final date = e == null ? null : DateFormat('d MMM y', 'tr_TR');
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        if (s != null && e != null) ...[
          AppCard(
            tone: AppCardTone.peach,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Eyebrow('Bugün'),
                const SizedBox(height: 4),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: '$currentWeek. hafta',
                        style: theme.textTheme.headlineMedium,
                      ),
                      if (currentDays case final d? when d > 0)
                        TextSpan(
                          text: '  $d gün',
                          style: theme.textTheme.titleMedium,
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                LinearProgressIndicator(
                  value: (currentWeek / 40).clamp(0, 1),
                  color: AppColors.primary,
                  backgroundColor: AppColors.deep.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(999),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        date!.format(s),
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                    Text(
                      'Tahmini ${date.format(e)}',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
        // Açıklama yalnızca görsel; kareler kendi etiketlerini okutur.
        const ExcludeSemantics(child: _Legend()),
        const SizedBox(height: 20),
        for (var i = 0; i < _trimesters.length; i++) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${i + 1}. trimester',
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                Text(
                  '${_trimesters[i].$1}–${_trimesters[i].$2}. hafta',
                  style: theme.textTheme.bodySmall,
                ),
              ],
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
                  hasAppointment: appointmentWeeks.contains(w),
                  onTap: () => onOpenWeek(w),
                ),
            ],
          ),
          const SizedBox(height: 24),
        ],
        if (e != null) ...[
          Text('Sırada', style: theme.textTheme.titleLarge),
          const SizedBox(height: 12),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (final (i, u) in [
                  ...upcoming,
                  (week: 40, title: 'Tahmini doğum', at: e),
                ].indexed) ...[
                  if (i > 0) const Divider(),
                  _UpcomingRow(
                    item: u,
                    estimate: i == upcoming.length,
                    onTap: () => onOpenWeek(u.week.clamp(1, 40)),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodySmall;
    Widget item(Widget mark, String text) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        mark,
        const SizedBox(width: 6),
        Text(text, style: style),
      ],
    );
    Widget box(Color fill, {Color? border}) => Container(
      width: 12,
      height: 12,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(3),
        border: border == null ? null : Border.all(color: border),
      ),
    );
    return Wrap(
      spacing: 12,
      runSpacing: 8,
      children: [
        item(box(AppColors.seafoam), 'Geçti'),
        item(box(AppColors.primary), 'Bu hafta'),
        item(
          Container(
            width: 6,
            height: 6,
            decoration: const BoxDecoration(
              color: AppColors.clay,
              shape: BoxShape.circle,
            ),
          ),
          'Randevu',
        ),
        item(box(AppColors.white, border: AppColors.clay), 'Tahmini doğum'),
      ],
    );
  }
}

class _UpcomingRow extends StatelessWidget {
  const _UpcomingRow({
    required this.item,
    required this.estimate,
    required this.onTap,
  });

  final CalendarUpcoming item;
  final bool estimate;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final when = estimate
        ? DateFormat('d MMMM y', 'tr_TR').format(item.at)
        : DateFormat('d MMMM EEEE, HH:mm', 'tr_TR').format(item.at);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: estimate ? AppColors.clay : AppColors.stone,
                ),
              ),
              child: Text(
                '${item.week}. hf',
                style: theme.textTheme.labelSmall,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.title, style: theme.textTheme.titleMedium),
                  Text(when, style: theme.textTheme.bodySmall),
                ],
              ),
            ),
            if (!estimate)
              const Icon(Icons.chevron_right, color: AppColors.muted),
          ],
        ),
      ),
    );
  }
}

class _WeekTile extends StatelessWidget {
  const _WeekTile({
    required this.week,
    required this.isCurrent,
    required this.isPast,
    required this.hasAppointment,
    required this.onTap,
  });

  final int week;
  final bool isCurrent;
  final bool isPast;
  final bool hasAppointment;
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
    final label = [
      '$week. hafta',
      if (isCurrent) 'Bu hafta',
      if (hasAppointment) 'randevu var',
    ].join(', ');

    return Semantics(
      label: label,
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
          child: Stack(
            alignment: Alignment.center,
            children: [
              Text(
                '$week',
                style: TextStyle(
                  color: foreground,
                  fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              if (hasAppointment)
                Positioned(
                  bottom: 5,
                  child: Container(
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(
                      color: isCurrent ? AppColors.white : AppColors.clay,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
