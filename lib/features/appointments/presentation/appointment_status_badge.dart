import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../domain/appointment.dart';
import 'appointment_format.dart';

/// Durum rozeti: renk tek başına anlam taşımaz, ikon ve kelime her zaman var.
/// Planlandı (gök, saat), Tamamlandı (çam açığı, tik), İptal (kum, çarpı).
class AppointmentStatusBadge extends StatelessWidget {
  const AppointmentStatusBadge({
    super.key,
    required this.status,
    this.onTinted = false,
  });

  final AppointmentStatus status;

  /// Renkli (gök) kart üstünde: zemin beyaz, yoksa rozet kartta kaybolur.
  final bool onTinted;

  @override
  Widget build(BuildContext context) {
    final (icon, background, foreground) = switch (status) {
      AppointmentStatus.planned => (
        Icons.schedule,
        AppColors.aqua,
        AppColors.deep,
      ),
      AppointmentStatus.completed => (
        Icons.check,
        AppColors.seafoam,
        AppColors.primaryDark,
      ),
      AppointmentStatus.cancelled => (
        Icons.close,
        AppColors.paper,
        AppColors.muted,
      ),
    };
    return Container(
      constraints: const BoxConstraints(minHeight: 26),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: onTinted ? AppColors.white : background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: foreground),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              appointmentStatusLabel(status),
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: foreground,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
