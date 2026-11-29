import 'package:flutter/material.dart';
import 'package:yanibasi_app/app/theme.dart';

/// `info` gök, `warning` ten, `note` bal, `outline` saydam + `stone` kenarlık.
enum InfoBannerTone { info, warning, note, outline }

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
    final color = switch (tone) {
      InfoBannerTone.info => AppColors.aqua,
      InfoBannerTone.warning => AppColors.peach,
      InfoBannerTone.note => AppColors.butter,
      InfoBannerTone.outline => Colors.transparent,
    };
    final defaultIcon = switch (tone) {
      InfoBannerTone.info => Icons.lightbulb_outline,
      InfoBannerTone.warning => Icons.info_outline,
      InfoBannerTone.note => Icons.sticky_note_2_outlined,
      InfoBannerTone.outline => Icons.info_outline,
    };
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
        border: tone == InfoBannerTone.outline
            ? Border.all(color: AppColors.stone)
            : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon ?? defaultIcon, size: 20, color: AppColors.deep),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(fontSize: 14, height: 20 / 14),
            ),
          ),
        ],
      ),
    );
  }
}
