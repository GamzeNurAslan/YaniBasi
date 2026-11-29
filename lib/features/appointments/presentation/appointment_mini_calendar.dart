import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/app_card.dart';

/// İki haftalık mini takvim (PNG 17): bu hafta + gelecek hafta, Pazartesi
/// başlangıçlı. Bugün kil halka; randevulu gün gök daire + kil nokta; geçmiş
/// günler soluk. Randevulu güne dokunmak [onOpenDay] çağırır.
class AppointmentMiniCalendar extends StatelessWidget {
  const AppointmentMiniCalendar({
    super.key,
    required this.today,
    required this.appointmentDays,
    this.onOpenDay,
  });

  /// Yalnızca tarih (saat yok).
  final DateTime today;

  /// Randevusu olan günler (yalnızca tarih).
  final Set<DateTime> appointmentDays;
  final void Function(DateTime day)? onOpenDay;

  static const weekdays = ['Pt', 'Sa', 'Ça', 'Pe', 'Cu', 'Ct', 'Pz'];

  /// Bu haftanın pazartesisi.
  static DateTime mondayOf(DateTime day) =>
      DateTime(day.year, day.month, day.day - (day.weekday - 1));

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final monday = mondayOf(today);
    final days = [
      for (var i = 0; i < 14; i++)
        DateTime(monday.year, monday.month, monday.day + i),
    ];
    return AppCard(
      padding: const EdgeInsets.fromLTRB(12, 16, 12, 12),
      child: Column(
        children: [
          ExcludeSemantics(
            child: Row(
              children: [
                for (final w in weekdays)
                  Expanded(
                    child: Center(
                      child: Text(
                        w,
                        style: theme.labelSmall?.copyWith(
                          color: AppColors.muted,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          for (var row = 0; row < 2; row++)
            Row(
              children: [
                for (final d in days.sublist(row * 7, row * 7 + 7))
                  Expanded(child: _day(context, d)),
              ],
            ),
        ],
      ),
    );
  }

  Widget _day(BuildContext context, DateTime d) {
    final isToday = d == today;
    final isPast = d.isBefore(today);
    final has = appointmentDays.contains(d);
    final style = Theme.of(context).textTheme.bodyLarge?.copyWith(
      color: isPast ? AppColors.pebble : AppColors.ink,
      fontWeight: has ? FontWeight.w700 : FontWeight.w400,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final label = [
      '${d.day}',
      if (isToday) 'bugün',
      if (has) 'randevu var',
    ].join(', ');
    return Semantics(
      container: true,
      label: label,
      button: has,
      excludeSemantics: true,
      child: InkResponse(
        onTap: has && onOpenDay != null ? () => onOpenDay!(d) : null,
        radius: 24,
        child: SizedBox(
          height: 48,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: has ? AppColors.aqua : null,
                  border: isToday
                      ? Border.all(color: AppColors.clay, width: 1.5)
                      : null,
                ),
                alignment: Alignment.center,
                child: Text('${d.day}', style: style),
              ),
              if (has)
                Positioned(
                  bottom: 2,
                  child: Container(
                    width: 5,
                    height: 5,
                    decoration: const BoxDecoration(
                      color: AppColors.clay,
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
