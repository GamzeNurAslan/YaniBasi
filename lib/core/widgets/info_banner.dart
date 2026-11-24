import 'package:flutter/material.dart';

enum InfoBannerTone { info, warning }

class InfoBanner extends StatelessWidget {
  const InfoBanner({
    super.key,
    required this.text,
    this.tone = InfoBannerTone.info,
    this.icon,
  });

  final String text;
  final InfoBannerTone tone;

  /// Verilmezse tona göre varsayılan ikon.
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final warning = tone == InfoBannerTone.warning;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: warning ? scheme.secondaryContainer : scheme.tertiaryContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon ?? (warning ? Icons.info_outline : Icons.lightbulb_outline),
            color: scheme.onSurface,
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
