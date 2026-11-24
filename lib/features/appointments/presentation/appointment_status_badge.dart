import 'package:flutter/material.dart';

import '../domain/appointment.dart';
import 'appointment_format.dart';

/// Durum rozeti: renk tek başına anlam taşımaz, ikon ve metin de vardır.
class AppointmentStatusBadge extends StatelessWidget {
  const AppointmentStatusBadge({super.key, required this.status});

  final AppointmentStatus status;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (icon, color) = switch (status) {
      AppointmentStatus.planned => (Icons.event_outlined, scheme.surface),
      AppointmentStatus.completed => (
        Icons.check_circle_outline,
        scheme.primaryContainer,
      ),
      AppointmentStatus.cancelled => (
        Icons.cancel_outlined,
        scheme.surfaceContainerHigh,
      ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: scheme.onSurface),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              appointmentStatusLabel(status),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}
