import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/bottom_action_bar.dart';
import '../../../core/widgets/icon_badge.dart';
import '../domain/appointment.dart';
import '../domain/reminder_time.dart';
import 'appointment_list_view.dart';
import 'appointment_status_badge.dart';

/// Onay diyaloğu; "Vazgeç" `false` döner.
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
  Future<void> Function(AppointmentStatus) onChangeStatus,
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

enum _MenuAction { cancel, delete }

/// AppBar eylemleri (PNG 18): kalem "Düzenle", "⋮" menüsünde "İptal et" (yalnızca
/// planlanmışta) ve "Sil". Onay diyalogları buradadır.
class AppointmentDetailActions extends StatelessWidget {
  const AppointmentDetailActions({
    super.key,
    required this.appointment,
    required this.onEdit,
    required this.onChangeStatus,
    required this.onDelete,
  });

  final Appointment appointment;
  final VoidCallback onEdit;
  final Future<void> Function(AppointmentStatus status) onChangeStatus;
  final Future<void> Function() onDelete;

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
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: 'Düzenle',
          icon: const Icon(Icons.edit_outlined),
          onPressed: onEdit,
        ),
        PopupMenuButton<_MenuAction>(
          tooltip: 'Diğer işlemler',
          icon: const Icon(Icons.more_vert),
          onSelected: (action) => switch (action) {
            _MenuAction.cancel => _changeStatus(
              context,
              AppointmentStatus.cancelled,
              onChangeStatus,
            ),
            _MenuAction.delete => _delete(context),
          },
          itemBuilder: (_) => [
            if (appointment.status == AppointmentStatus.planned)
              const PopupMenuItem(
                value: _MenuAction.cancel,
                child: Text('İptal et'),
              ),
            const PopupMenuItem(value: _MenuAction.delete, child: Text('Sil')),
          ],
        ),
      ],
    );
  }
}

/// Randevu ayrıntısının saf görünümü; veri çekme ve yönlendirme içermez.
///
/// [questionsSection] sınırlı yükseklikte verilmelidir (içindeki soru
/// görünümü `Expanded` kullanır); iptal edilmiş randevuda soruların salt
/// okunur olması screen'in işidir. Düzenle / İptal et / Sil
/// [AppointmentDetailActions] ile AppBar'dadır.
class AppointmentDetailView extends StatelessWidget {
  const AppointmentDetailView({
    super.key,
    required this.appointment,
    required this.questionsSection,
    required this.onEdit,
    required this.onChangeStatus,
    this.today,
    this.week,
    this.askedCount,
    this.questionCount,
  });

  final Appointment appointment;
  final Widget questionsSection;
  final VoidCallback onEdit;
  final Future<void> Function(AppointmentStatus status) onChangeStatus;

  /// Bugün (yalnızca tarih); verilirse "4 gün sonra".
  final DateTime? today;

  /// Randevunun gebelik haftası; hesaplanabiliyorsa "25. hafta".
  final int? week;

  /// "0 / 3 soruldu"; ikisi de verilirse görünür.
  final int? askedCount;
  final int? questionCount;

  /// "3 Aralık Perşembe, 10:30".
  static String sentenceDate(DateTime at) =>
      DateFormat('d MMMM EEEE, HH:mm', 'tr_TR').format(at);

  /// "1 gün önce · 2 Ara, 10:30".
  static String reminderText(DateTime at, int offsetMinutes) {
    final when = at.subtract(Duration(minutes: offsetMinutes));
    return '${reminderOffsetLabel(offsetMinutes)} · '
        '${DateFormat('d MMM, HH:mm', 'tr_TR').format(when)}';
  }

  @override
  Widget build(BuildContext context) {
    final a = appointment;
    final theme = Theme.of(context).textTheme;
    final reminder =
        a.reminderOffsetMinutes != null &&
            reminderOffsetOptions.contains(a.reminderOffsetMinutes)
        ? a.reminderOffsetMinutes
        : null;
    final sub = [
      if (today case final t?)
        AppointmentListView.relativeDay(a.scheduledAt, t),
      if (week case final w?) '$w. hafta',
    ].join(' · ');
    final rows = [
      if (_has(a.doctorName))
        (Icons.medical_services_outlined, 'Doktor', a.doctorName!.trim()),
      if (_has(a.location)) (Icons.place_outlined, 'Yer', a.location!.trim()),
      if (reminder != null)
        (
          Icons.notifications_none_outlined,
          'Hatırlatma',
          reminderText(a.scheduledAt, reminder),
        ),
    ];

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: AppointmentStatusBadge(status: a.status),
                  ),
                  const SizedBox(height: 12),
                  Text(a.title, style: theme.headlineMedium),
                  const SizedBox(height: 4),
                  Text(
                    sentenceDate(a.scheduledAt),
                    style: theme.titleLarge?.copyWith(
                      fontFamily: 'Fraunces',
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  if (sub.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(sub, style: theme.bodySmall),
                  ],
                  if (rows.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    AppCard(
                      padding: EdgeInsets.zero,
                      child: Column(
                        children: [
                          for (final (i, (icon, label, value))
                              in rows.indexed) ...[
                            if (i > 0) const Divider(height: 1),
                            _InfoRow(icon: icon, label: label, value: value),
                          ],
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 28),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Doktoruna soracakların',
                          style: theme.titleLarge,
                        ),
                      ),
                      if (askedCount != null && questionCount != null)
                        Text(
                          '$askedCount / $questionCount soruldu',
                          style: theme.bodySmall,
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  questionsSection,
                  const SizedBox(height: 20),
                  Text('Notlar', style: theme.titleLarge),
                  const SizedBox(height: 12),
                  if (_has(a.notes))
                    AppCard(
                      tone: AppCardTone.sand,
                      child: Text(a.notes!, style: theme.bodyMedium),
                    )
                  else
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: onEdit,
                        icon: const Icon(Icons.notes_outlined),
                        label: const Text('Randevu notu ekle'),
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (a.status == AppointmentStatus.planned)
            BottomActionBar(
              child: AppButton(
                label: 'Tamamlandı olarak işaretle',
                icon: Icons.check,
                variant: AppButtonVariant.tonal,
                onPressed: () => _changeStatus(
                  context,
                  AppointmentStatus.completed,
                  onChangeStatus,
                ),
              ),
            ),
        ],
      ),
    );
  }

  static bool _has(String? value) => value != null && value.trim().isNotEmpty;
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          IconBadge(icon: icon, tone: IconBadgeTone.sand),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: theme.bodySmall),
                Text(value, style: theme.titleMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
