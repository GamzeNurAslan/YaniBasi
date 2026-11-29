import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/dates/calendar_date.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/date_box.dart';
import '../domain/home_format.dart';

/// Ana sayfadaki sıradaki randevu: gök kart, tek satır. Veri ve saat dışarıdan
/// gelir (view saf).
class NextAppointmentCard extends StatelessWidget {
  const NextAppointmentCard({
    super.key,
    required this.title,
    required this.scheduledAt,
    required this.now,
    this.onTap,
  });

  final String title;
  final DateTime scheduledAt;
  final DateTime now;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final days = CalendarDate.daysBetween(
      CalendarDate.dateOnly(now),
      CalendarDate.dateOnly(scheduledAt),
    );
    final relative = relativeDayLabel(days);
    return AppCard(
      tone: AppCardTone.sky,
      onTap: onTap,
      child: Row(
        children: [
          DateBox(date: scheduledAt),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Yaklaşan randevun',
                      style: theme.labelMedium?.copyWith(
                        letterSpacing: 0,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (relative.isNotEmpty)
                      Flexible(
                        child: Text(
                          ' · $relative',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.labelMedium?.copyWith(
                            letterSpacing: 0,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(title, style: theme.titleLarge),
                const SizedBox(height: 2),
                Text(
                  DateFormat.Hm('tr_TR').format(scheduledAt),
                  style: theme.bodySmall,
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right),
        ],
      ),
    );
  }
}

/// Randevu yokken: beyaz kart, tek cümle ve ekleme bağlantısı.
class NoAppointmentCard extends StatelessWidget {
  const NoAppointmentCard({super.key, required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        children: [
          const Expanded(child: Text('Yaklaşan randevun yok')),
          AppButton(
            label: 'Randevu ekle',
            variant: AppButtonVariant.text,
            onPressed: onAdd,
          ),
        ],
      ),
    );
  }
}
