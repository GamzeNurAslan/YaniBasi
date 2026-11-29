import 'package:flutter/material.dart';

import '../core/widgets/app_button.dart';
import '../core/widgets/big_circle_button.dart';
import '../core/widgets/date_box.dart';
import '../core/widgets/severity_bars.dart';
import '../core/widgets/step_progress.dart';
import '../core/widgets/value_text.dart';
import '../core/widgets/week_ring.dart';
import '../core/widgets/app_card.dart';
import '../core/widgets/app_segmented.dart';
import '../core/widgets/app_text_field.dart';
import '../core/widgets/disclaimer_text.dart';
import '../core/widgets/empty_state.dart';
import '../core/widgets/error_state.dart';
import '../core/widgets/eyebrow.dart';
import '../core/widgets/icon_badge.dart';
import '../core/widgets/info_banner.dart';
import '../core/widgets/section_header.dart';

/// Yeni tasarımın temel bileşenleri: her ton ve çeşit bir örnekle (YT2.1).
/// Yalnızca gösterim; uygulama akışında kullanılmaz.
class BilesenOrnekleri extends StatelessWidget {
  const BilesenOrnekleri({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Eyebrow('Temel bileşenler'),
        const SizedBox(height: 8),
        Text('Bileşenler', style: theme.textTheme.headlineMedium),
        const SizedBox(height: 28),
        const SectionHeader(title: 'Kartlar'),
        const SizedBox(height: 12),
        for (final tone in AppCardTone.values) ...[
          AppCard(tone: tone, child: Text('Kart: ${tone.name}')),
          const SizedBox(height: 12),
        ],
        const SizedBox(height: 16),
        SectionHeader(title: 'Düğmeler', actionLabel: 'Hepsi', onAction: () {}),
        const SizedBox(height: 12),
        for (final variant in AppButtonVariant.values) ...[
          AppButton(label: variant.name, variant: variant, onPressed: () {}),
          const SizedBox(height: 8),
        ],
        AppButton(
          label: 'Simgeli',
          icon: Icons.add,
          variant: AppButtonVariant.tonal,
          size: AppButtonSize.small,
          onPressed: () {},
        ),
        const SizedBox(height: 28),
        const SectionHeader(title: 'Notlar'),
        const SizedBox(height: 12),
        for (final tone in InfoBannerTone.values) ...[
          InfoBanner(text: 'Not: ${tone.name}', tone: tone),
          const SizedBox(height: 8),
        ],
        const SizedBox(height: 20),
        const SectionHeader(title: 'İkon kutuları'),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final tone in IconBadgeTone.values)
              IconBadge(icon: Icons.favorite_border, tone: tone),
            const IconBadge(icon: Icons.favorite_border, large: true),
          ],
        ),
        const SizedBox(height: 28),
        const SectionHeader(title: 'Bölümlü kontrol'),
        const SizedBox(height: 12),
        AppSegmented<int>(
          segments: const [
            AppSegment(value: 1, label: 'Ölçümler'),
            AppSegment(value: 2, label: 'Belirtiler'),
          ],
          selected: 1,
          onChanged: (_) {},
        ),
        const SizedBox(height: 28),
        const SectionHeader(title: 'Alan'),
        const SizedBox(height: 12),
        const AppTextField(label: 'E-posta', hint: 'ornek@ornek.com'),
        const SizedBox(height: 16),
        const DisclaimerText('Bu bir örnek sorumluluk notudur.'),
        const SizedBox(height: 28),
        const SectionHeader(title: 'Özel bileşenler'),
        const SizedBox(height: 12),
        Center(
          child: WeekRing(
            weeks: 24,
            child: Text('24', style: theme.textTheme.displayLarge),
          ),
        ),
        const SizedBox(height: 20),
        const StepProgress(current: 1, labels: ['Hesap', 'Rıza', 'Gebelik']),
        const SizedBox(height: 20),
        Row(
          children: [
            DateBox(date: DateTime(2026, 12, 3)),
            const SizedBox(width: 12),
            DateBox(date: DateTime(2026, 8, 20), dim: true, compact: true),
            const SizedBox(width: 20),
            const ValueText('64,2', unit: 'kg'),
            const SizedBox(width: 20),
            const SeverityBars(level: 3),
          ],
        ),
        const SizedBox(height: 20),
        const Center(
          child: BigCircleButton(
            label: 'Başlat',
            sublabel: 'Kasılma başladığında dokun',
          ),
        ),
        const SizedBox(height: 28),
        const SizedBox(
          height: 260,
          child: EmptyState(
            title: 'Henüz kayıt yok',
            message: 'İlk kaydını ekle.',
            actionLabel: 'Ekle',
            onAction: null,
          ),
        ),
        const ErrorState(message: 'Kayıtlar yüklenemedi.'),
      ],
    );
  }
}
