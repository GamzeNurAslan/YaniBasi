import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/section_header.dart';
import '../domain/appointment.dart';
import '../domain/reminder_time.dart';
import 'appointment_format.dart';
import 'appointment_status_badge.dart';

/// Randevu ayrıntısının saf görünümü; veri çekme ve yönlendirme içermez.
///
/// [questionsSection] sınırlı yükseklikte verilmelidir (içindeki soru
/// görünümü `Expanded` kullanır); iptal edilmiş randevuda soruların salt
/// okunur olması screen'in işidir.
class AppointmentDetailView extends StatelessWidget {
  const AppointmentDetailView({
    super.key,
    required this.appointment,
    required this.questionsSection,
    required this.onEdit,
    required this.onChangeStatus,
    required this.onDelete,
  });

  final Appointment appointment;
  final Widget questionsSection;
  final VoidCallback onEdit;
  final Future<void> Function(AppointmentStatus status) onChangeStatus;
  final Future<void> Function() onDelete;

  Future<bool> _confirm(
    BuildContext context, {
    required String title,
    required String message,
    required String confirmLabel,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(confirmLabel),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }

  Future<void> _changeStatus(
    BuildContext context,
    AppointmentStatus status,
  ) async {
    final completing = status == AppointmentStatus.completed;
    final ok = await _confirm(
      context,
      title: completing
          ? 'Bu randevuyu tamamlandı olarak işaretlemek istiyor musun?'
          : 'Bu randevuyu iptal etmek istiyor musun?',
      message: completing
          ? 'Randevu listede "Tamamlandı" olarak kalır.'
          : 'Randevu listede "İptal edildi" olarak kalır, hatırlatma '
                'gönderilmez.',
      confirmLabel: completing ? 'İşaretle' : 'İptal et',
    );
    if (ok) await onChangeStatus(status);
  }

  Future<void> _delete(BuildContext context) async {
    final ok = await _confirm(
      context,
      title: 'Bu randevuyu silmek istiyor musun?',
      message: 'Randevu ve soruları silinecek.',
      confirmLabel: 'Sil',
    );
    if (ok) await onDelete();
  }

  @override
  Widget build(BuildContext context) {
    final a = appointment;
    final reminder = reminderOffsetOptions.contains(a.reminderOffsetMinutes)
        ? a.reminderOffsetMinutes
        : null;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppCard(
              color: AppColors.butter,
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    a.title,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  AppointmentStatusBadge(status: a.status),
                  const SizedBox(height: 12),
                  _InfoRow(
                    icon: Icons.schedule_outlined,
                    text: formatAppointmentAt(a.scheduledAt),
                  ),
                  if (_has(a.doctorName))
                    _InfoRow(icon: Icons.person_outline, text: a.doctorName!),
                  if (_has(a.location))
                    _InfoRow(icon: Icons.place_outlined, text: a.location!),
                  if (reminder != null)
                    _InfoRow(
                      icon: Icons.notifications_none_outlined,
                      text: 'Hatırlatma: ${reminderOffsetLabel(reminder)}',
                    ),
                  if (_has(a.notes))
                    _InfoRow(icon: Icons.notes_outlined, text: a.notes!)
                  else
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: TextButton.icon(
                        onPressed: onEdit,
                        icon: const Icon(Icons.notes_outlined),
                        label: const Text('Randevu notu ekle'),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (a.status == AppointmentStatus.planned) ...[
              AppButton(
                label: 'Tamamlandı olarak işaretle',
                onPressed: () =>
                    _changeStatus(context, AppointmentStatus.completed),
              ),
              const SizedBox(height: 8),
              AppButton(
                label: 'İptal et',
                variant: AppButtonVariant.secondary,
                onPressed: () =>
                    _changeStatus(context, AppointmentStatus.cancelled),
              ),
              const SizedBox(height: 8),
            ],
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: 'Düzenle',
                    variant: AppButtonVariant.text,
                    onPressed: onEdit,
                  ),
                ),
                Expanded(
                  child: AppButton(
                    label: 'Sil',
                    variant: AppButtonVariant.text,
                    onPressed: () => _delete(context),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const SectionHeader(title: 'Sorular'),
            const SizedBox(height: 8),
            questionsSection,
          ],
        ),
      ),
    );
  }

  static bool _has(String? value) => value != null && value.trim().isNotEmpty;
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
