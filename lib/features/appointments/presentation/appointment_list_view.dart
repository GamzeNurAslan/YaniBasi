import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/icon_badge.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/section_header.dart';
import '../domain/appointment.dart';
import 'appointment_format.dart';
import 'appointment_status_badge.dart';

/// Randevu listesinin saf görünümü; veri çekme ve yönlendirme içermez.
class AppointmentListView extends StatelessWidget {
  const AppointmentListView({
    super.key,
    required this.upcoming,
    required this.past,
    required this.onOpen,
    required this.onAdd,
  });

  final List<Appointment> upcoming;
  final List<Appointment> past;
  final void Function(Appointment) onOpen;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final isEmpty = upcoming.isEmpty && past.isEmpty;
    return SafeArea(
      child: Stack(
        children: [
          if (isEmpty)
            EmptyState(
              message:
                  'Henüz randevu eklemedin. İlk randevunu eklemek için + '
                  'düğmesine dokun.',
              icon: Icons.event_outlined,
              actionLabel: 'Randevu ekle',
              onAction: onAdd,
            )
          else
            ListView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 96),
              children: [
                const SectionHeader(title: 'Yaklaşan'),
                const SizedBox(height: 12),
                if (upcoming.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 12),
                    child: Text('Yaklaşan randevun yok.'),
                  )
                else
                  for (final item in upcoming)
                    _tile(context, item, upcoming: true),
                const SizedBox(height: 12),
                const SectionHeader(title: 'Geçmiş'),
                const SizedBox(height: 12),
                if (past.isEmpty)
                  const Text('Geçmiş randevun yok.')
                else
                  for (final item in past) _tile(context, item),
              ],
            ),
          Positioned(
            right: 20,
            bottom: 20,
            child: FloatingActionButton(
              tooltip: 'Randevu ekle',
              onPressed: onAdd,
              child: const Icon(Icons.add),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tile(
    BuildContext context,
    Appointment item, {
    bool upcoming = false,
  }) {
    final details = [
      if (item.doctorName != null && item.doctorName!.isNotEmpty)
        item.doctorName!,
      if (item.location != null && item.location!.isNotEmpty) item.location!,
    ].join(' · ');
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        color: upcoming ? AppColors.butter : null,
        onTap: () => onOpen(item),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IconBadge(
              icon: Icons.event_outlined,
              color: upcoming
                  ? null
                  : Theme.of(context).colorScheme.surfaceContainerHigh,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(formatAppointmentAt(item.scheduledAt)),
                  if (details.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(details),
                  ],
                  const SizedBox(height: 12),
                  AppointmentStatusBadge(status: item.status),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
