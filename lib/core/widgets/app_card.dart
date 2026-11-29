import 'package:flutter/material.dart';
import 'package:yanibasi_app/app/theme.dart';

/// Kart tonları (docs/ui/tasarim-kurallari.md §1). `plain` beyaz + `stone`
/// kenarlık; diğerleri kenarlıksız pastel yüzey; `dark` koyu zemin, beyaz metin.
enum AppCardTone { plain, peach, sky, honey, mint, sand, dark }

extension AppCardToneColor on AppCardTone {
  Color get background => switch (this) {
    AppCardTone.plain => AppColors.white,
    AppCardTone.peach => AppColors.peach,
    AppCardTone.sky => AppColors.aqua,
    AppCardTone.honey => AppColors.butter,
    AppCardTone.mint => AppColors.seafoam,
    AppCardTone.sand => AppColors.paper,
    AppCardTone.dark => AppColors.deep,
  };
}

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.tone = AppCardTone.plain,
    this.color,
    this.onTap,
    this.padding = const EdgeInsets.all(20),
  });

  final Widget child;
  final AppCardTone tone;

  /// Eski çağrılar için; verilirse `tone`'u ezer (YT11'de kaldırılır).
  final Color? color;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final dark = color == null && tone == AppCardTone.dark;
    final bordered = color == null && tone == AppCardTone.plain;
    Widget content = Padding(padding: padding, child: child);
    if (dark) {
      content = DefaultTextStyle.merge(
        style: const TextStyle(color: AppColors.white),
        child: IconTheme.merge(
          data: const IconThemeData(color: AppColors.white),
          child: content,
        ),
      );
    }
    return Card(
      color: color ?? tone.background,
      // Pastel kartta kenarlık yok; beyaz kart temadaki `stone` kenarlığı korur.
      shape: bordered
          ? null
          : RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(onTap: onTap, child: content),
    );
  }
}
