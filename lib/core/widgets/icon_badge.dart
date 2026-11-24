import 'package:flutter/material.dart';

/// Kartların başındaki yuvarlak ikon rozeti: beyaz daire, petrol ikon.
class IconBadge extends StatelessWidget {
  const IconBadge({super.key, required this.icon, this.color});

  final IconData icon;

  /// Daire rengi; verilmezse beyaz.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: color ?? scheme.surface,
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: scheme.primary),
    );
  }
}
