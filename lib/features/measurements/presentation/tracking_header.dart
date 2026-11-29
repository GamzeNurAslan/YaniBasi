import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/app_segmented.dart';
import '../../../core/widgets/eyebrow.dart';

enum TrackingTab { measurements, symptoms }

/// Takip sekmesinin başlığı (PNG 13, 15): hafta etiketi + "Takip", sağda
/// rapor kısayolu (ve varsa Health Connect aktarımı), altında
/// Ölçümler / Belirti günlüğü bölümlü kontrolü. Saf görünüm.
class TrackingHeader extends StatelessWidget {
  const TrackingHeader({
    super.key,
    required this.tab,
    required this.onTab,
    this.weekLabel,
    this.onOpenReport,
    this.onImport,
  });

  final TrackingTab tab;
  final ValueChanged<TrackingTab> onTab;
  final String? weekLabel;
  final VoidCallback? onOpenReport;
  final VoidCallback? onImport;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (weekLabel case final week?) Eyebrow(week),
                  Text('Takip', style: theme.textTheme.headlineMedium),
                ],
              ),
            ),
            if (onImport case final import?)
              _RoundAction(
                tooltip: 'Health Connect\'ten aktar',
                icon: Icons.download_outlined,
                onPressed: import,
              ),
            if (onOpenReport case final report?) ...[
              const SizedBox(width: 8),
              _RoundAction(
                tooltip: 'Doktor için rapor',
                icon: Icons.description_outlined,
                onPressed: report,
              ),
            ],
          ],
        ),
        const SizedBox(height: 16),
        AppSegmented<TrackingTab>(
          segments: const [
            AppSegment(value: TrackingTab.measurements, label: 'Ölçümler'),
            AppSegment(value: TrackingTab.symptoms, label: 'Belirti günlüğü'),
          ],
          selected: tab,
          onChanged: (t) {
            if (t != tab) onTab(t);
          },
        ),
      ],
    );
  }
}

/// 44'lük yuvarlak, kenarlıklı ikon düğmesi (dokunma alanı 48).
class _RoundAction extends StatelessWidget {
  const _RoundAction({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon, color: AppColors.deep),
      style: IconButton.styleFrom(
        backgroundColor: AppColors.white,
        side: const BorderSide(color: AppColors.stone),
        minimumSize: const Size(48, 48),
      ),
    );
  }
}
