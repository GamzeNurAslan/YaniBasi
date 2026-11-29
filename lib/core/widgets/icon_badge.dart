import 'package:flutter/material.dart';
import 'package:yanibasi_app/app/theme.dart';

enum IconBadgeTone { mint, peach, sky, honey, sand, dark }

/// Kartların başındaki ikon kutusu: 40×40 (büyük 48×48), köşe 12 (büyük 14).
class IconBadge extends StatelessWidget {
  const IconBadge({
    super.key,
    required this.icon,
    this.color,
    this.tone = IconBadgeTone.mint,
    this.large = false,
  });

  final IconData icon;

  /// Eski çağrılar için kutu rengi; verilirse `tone` zemini yerine kullanılır.
  final Color? color;
  final IconBadgeTone tone;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = switch (tone) {
      IconBadgeTone.mint => (AppColors.seafoam, AppColors.primaryDark),
      IconBadgeTone.peach => (AppColors.peach, AppColors.deep),
      IconBadgeTone.sky => (AppColors.aqua, AppColors.deep),
      IconBadgeTone.honey => (AppColors.butter, AppColors.deep),
      IconBadgeTone.sand => (AppColors.paper, AppColors.deep),
      IconBadgeTone.dark => (AppColors.deep, AppColors.white),
    };
    final side = large ? 48.0 : 40.0;
    return Container(
      width: side,
      height: side,
      decoration: BoxDecoration(
        color: color ?? background,
        borderRadius: BorderRadius.circular(large ? 14 : 12),
      ),
      child: Icon(icon, size: large ? 24 : 20, color: foreground),
    );
  }
}
