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
    final showCountdown = !isToday && !age.isBeyond42Weeks;

    return AppCard(
      color: scheme.secondaryContainer,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: scheme.secondary,
              borderRadius: BorderRadius.circular(100),
            ),
            child: Text(
              '${age.trimester}. trimester',
              style: textTheme.labelLarge?.copyWith(color: scheme.onSecondary),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            _mainText,
            style: textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          Semantics(
            label: 'Gebelik ilerlemesi: $_mainText',
            excludeSemantics: true,
            child: _ProgressBar(value: progress),
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isToday)
                  _InfoRow(
                    icon: Icons.event_outlined,
                    child: Text(
                      'Tahmini doğum tarihi bugün',
                      style: textTheme.titleMedium,
                    ),
                  )
                else ...[
                  if (showCountdown) ...[
                    _InfoRow(
                      icon: Icons.hourglass_bottom_outlined,
                      child: Text(
                        age.isPastDue
                            ? 'Tahmini tarih ${-age.daysToEdd} gün önceydi.'
                            : 'Tahmini doğuma ${age.daysToEdd} gün',
                        style: textTheme.titleMedium,
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  _InfoRow(
                    icon: Icons.event_outlined,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Tahmini doğum tarihi: '
                          '${DateFormat('d MMMM y', 'tr_TR').format(age.edd)}',
                        ),
                        Text(_sourceText, style: textTheme.bodySmall),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (age.isBeyond42Weeks) ...[
            const SizedBox(height: 16),
            const InfoBanner(
              text: 'Tahmini doğum tarihi geçti. Bilgilerini güncelle ya da gebelik takibini sonlandır.',
              tone: InfoBannerTone.warning,
            ),
          ],
          if (onOpenWeek != null || onOpenCalendar != null) ...[
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (onOpenWeek != null)
                  FilledButton(
                    onPressed: onOpenWeek,
                    child: const Text('Bu haftayı oku'),
                  ),
                if (onOpenCalendar != null)
                  OutlinedButton(
                    onPressed: onOpenCalendar,
                    child: const Text('Takvim'),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          Text(Disclaimers.estimate, style: textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.child});

  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 80) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color),
              const SizedBox(height: 8),
              child,
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color),
            const SizedBox(width: 12),
            Expanded(child: child),
          ],
        );
      },
    );
  }
}

/// İlerleme çubuğu; 1. ve 2. trimester sınırları (98. ve 196. gün) ince
/// çizgiyle işaretlenir.
class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return ClipRRect(
      borderRadius: BorderRadius.circular(100),
      child: SizedBox(
        height: 12,
        child: Stack(
          fit: StackFit.expand,
          children: [
            LinearProgressIndicator(
              value: value,
              minHeight: 12,
              color: scheme.primary,
              backgroundColor: scheme.surface,
            ),
            LayoutBuilder(
              builder: (context, constraints) => Stack(
                children: [
                  for (final day in const [98, 196])
                    Positioned(
                      left: constraints.maxWidth * day / 280 - 1,
                      top: 0,
                      bottom: 0,
                      child: Container(
                        width: 2,
                        color: scheme.secondaryContainer,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
