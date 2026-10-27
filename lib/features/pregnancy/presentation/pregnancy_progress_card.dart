import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/info_banner.dart';
import '../../content/domain/disclaimers.dart';
import '../domain/gestational_age.dart';

/// Ana sayfadaki gebelik ilerleme kartı. Bütün değerler [GestationalAge]'den
/// gelir; kartta hesap yapılmaz.
class PregnancyProgressCard extends StatelessWidget {
  const PregnancyProgressCard({
    super.key,
    required this.age,
    this.onOpenWeek,
    this.onOpenCalendar,
  });

  final GestationalAge age;
  final VoidCallback? onOpenWeek;
  final VoidCallback? onOpenCalendar;

  String get _mainText => age.isBeyond42Weeks
      ? '42 haftayı geçti'
      : '${age.weeks} hafta ${age.days} gün';

  String get _sourceText => switch (age.eddSource) {
    EddSource.doctor => 'doktorunun verdiği tarih',
    EddSource.lmp => 'son adet tarihine göre',
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final progress = (age.gaDays / 280).clamp(0.0, 1.0).toDouble();
    final isToday = age.daysToEdd == 0;

    return AppCard(
      color: scheme.secondaryContainer,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: scheme.secondary,
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Text(
                  _mainText,
                  style: textTheme.titleMedium?.copyWith(
                    color: scheme.onSecondary,
                  ),
                ),
              ),
              Text('${age.trimester}. trimester', style: textTheme.titleMedium),
            ],
          ),
          const SizedBox(height: 16),
          Semantics(
            label: 'Gebelik ilerlemesi: $_mainText',
            excludeSemantics: true,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(100),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                color: scheme.primary,
                backgroundColor: scheme.outlineVariant,
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (isToday)
            Text('Tahmini doğum tarihi bugün', style: textTheme.titleMedium)
          else ...[
            if (!age.isPastDue)
              Text(
                'Tahmini doğuma ${age.daysToEdd} gün',
                style: textTheme.titleMedium,
              )
            else if (!age.isBeyond42Weeks)
              Text(
                'Tahmini tarih ${-age.daysToEdd} gün önceydi.',
                style: textTheme.titleMedium,
              ),
            const SizedBox(height: 8),
            Text(
              'Tahmini doğum tarihi: '
              '${DateFormat('d MMMM y', 'tr_TR').format(age.edd)}',
            ),
            Text(_sourceText, style: textTheme.bodySmall),
          ],
          if (age.isBeyond42Weeks) ...[
            const SizedBox(height: 16),
            const InfoBanner(
              text: 'Tahmini doğum tarihi geçti. Bilgilerini güncelle ya da gebelik takibini sonlandır.',
              tone: InfoBannerTone.warning,
            ),
          ],
          if (onOpenWeek != null || onOpenCalendar != null) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                if (onOpenWeek != null)
                  TextButton(
                    onPressed: onOpenWeek,
                    child: const Text('Bu haftayı oku'),
                  ),
                if (onOpenCalendar != null)
                  TextButton(
                    onPressed: onOpenCalendar,
                    child: const Text('Takvim'),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 8),
          Text(Disclaimers.estimate, style: textTheme.bodySmall),
        ],
      ),
    );
  }
}
