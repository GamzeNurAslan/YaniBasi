import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/disclaimer_text.dart';
import '../../../core/widgets/eyebrow.dart';
import '../../../core/widgets/info_banner.dart';
import '../../../core/widgets/week_ring.dart';
import '../../content/domain/disclaimers.dart';
import '../domain/gestational_age.dart';

/// Ana sayfadaki gebelik kartı: trimester rozeti, 40 çentikli hafta halkası,
/// tahmini doğum ve kalan gün. Bütün değerler [GestationalAge]'den gelir;
/// kartta hesap yapılmaz.
class PregnancyProgressCard extends StatelessWidget {
  const PregnancyProgressCard({
    super.key,
    required this.age,
    this.onOpenCalendar,
  });

  final GestationalAge age;
  final VoidCallback? onOpenCalendar;

  String get _mainText => age.isBeyond42Weeks
      ? '42 haftayı geçti'
      : '${age.weeks} hafta ${age.days} gün';

  String get _sourceText => switch (age.eddSource) {
    EddSource.doctor => 'doktorunun verdiği tarih',
    EddSource.lmp => 'son adet tarihine göre',
  };

  String get _remainingText {
    if (age.daysToEdd == 0) return 'Bugün';
    if (age.isPastDue) return '${-age.daysToEdd} gün önce';
    return '${age.daysToEdd} gün';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          tone: AppCardTone.peach,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(100),
                      border: Border.all(color: AppColors.stone),
                    ),
                    child: Text(
                      '${age.trimester}. trimester',
                      style: textTheme.labelLarge?.copyWith(
                        fontSize: 13,
                        color: AppColors.deep,
                      ),
                    ),
                  ),
                  const Spacer(),
                  if (onOpenCalendar != null)
                    TextButton(
                      onPressed: onOpenCalendar,
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('Takvim'),
                          SizedBox(width: 2),
                          Icon(Icons.chevron_right, size: 20),
                        ],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Center(
                child: Semantics(
                  label: 'Gebelik ilerlemesi: $_mainText',
                  excludeSemantics: true,
                  child: WeekRing(
                    weeks: age.weeks,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Eyebrow('Bu hafta'),
                        Text('${age.weeks}', style: textTheme.displayLarge),
                        Text(
                          age.isBeyond42Weeks
                              ? 'haftayı geçti'
                              : 'hafta · ${age.days} gün',
                          style: textTheme.titleSmall,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Divider(color: AppColors.deep.withValues(alpha: 0.1)),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _Stat(
                      label: 'Tahmini doğum',
                      value: DateFormat('d MMMM y', 'tr_TR').format(age.edd),
                      note: _sourceText,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _Stat(label: 'Kalan', value: _remainingText),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (age.isBeyond42Weeks) ...[
          const SizedBox(height: 12),
          const InfoBanner(
            text: 'Tahmini doğum tarihi geçti. Bilgilerini güncelle ya da gebelik takibini sonlandır.',
            tone: InfoBannerTone.warning,
          ),
        ],
        const SizedBox(height: 12),
        const DisclaimerText(Disclaimers.estimate),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, this.note});

  final String label;
  final String value;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: theme.bodySmall),
        const SizedBox(height: 2),
        Text(value, style: theme.titleMedium?.copyWith(fontSize: 17)),
        if (note != null) Text(note!, style: theme.bodySmall),
      ],
    );
  }
}
