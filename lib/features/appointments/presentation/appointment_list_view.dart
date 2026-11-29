import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_segmented.dart';
import '../../../core/widgets/date_box.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/eyebrow.dart';
import '../domain/appointment.dart';
import 'appointment_format.dart';
import 'appointment_mini_calendar.dart';
import 'appointment_status_badge.dart';

enum AppointmentTab { upcoming, past }

/// Randevu listesinin saf görünümü; veri çekme ve yönlendirme içermez.
///
/// Yeni tasarım (PNG 17, 26): iki haftalık mini takvim, "Yaklaşan (N) /
/// Geçmiş (N)" bölümlü kontrol, en yakın randevu gök kartta, sonrakiler beyaz;
/// "Yaklaşan" sekmesinde altta "Son geçenler" kompakt listesi.
class AppointmentListView extends StatefulWidget {
  const AppointmentListView({
    super.key,
    required this.upcoming,
    required this.past,
    required this.onOpen,
    required this.onAdd,
    this.today,
    this.nextQuestionCount,
  });

  final List<Appointment> upcoming;
  final List<Appointment> past;
  final void Function(Appointment) onOpen;
  final VoidCallback onAdd;

  /// Bugün (yalnızca tarih). Verilirse mini takvim ve "4 gün sonra" görünür.
  final DateTime? today;

  /// En yakın randevunun sorulmamış soru sayısı ("3 soru hazır").
  final int? nextQuestionCount;

  /// Göreli gün: "Bugün", "Yarın", "4 gün sonra".
  static String relativeDay(DateTime at, DateTime today) {
    final day = DateTime(at.year, at.month, at.day);
    final diff = DateTime.utc(
      day.year,
      day.month,
      day.day,
    ).difference(DateTime.utc(today.year, today.month, today.day)).inDays;
    return switch (diff) {
      0 => 'Bugün',
      1 => 'Yarın',
      < 0 => '${-diff} gün önce',
      _ => '$diff gün sonra',
    };
  }

  @override
  State<AppointmentListView> createState() => _AppointmentListViewState();
}

class _AppointmentListViewState extends State<AppointmentListView> {
  var _tab = AppointmentTab.upcoming;

  @override
  Widget build(BuildContext context) {
    final upcoming = widget.upcoming;
    final past = widget.past;
    final today = widget.today;
    final isEmpty = upcoming.isEmpty && past.isEmpty;
    final theme = Theme.of(context).textTheme;

    return Stack(
      children: [
        if (isEmpty)
          EmptyState(
            message:
                'Henüz randevu eklemedin. İlk randevunu eklemek için + '
                'düğmesine dokun.',
            icon: Icons.event_outlined,
            actionLabel: 'Randevu ekle',
            onAction: widget.onAdd,
          )
        else
          ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
            children: [
              if (today != null) ...[
                AppointmentMiniCalendar(
                  today: today,
                  appointmentDays: {
                    for (final a in upcoming)
                      if (a.status == AppointmentStatus.planned)
                        DateTime(
                          a.scheduledAt.year,
                          a.scheduledAt.month,
                          a.scheduledAt.day,
                        ),
                  },
                  onOpenDay: (day) {
                    for (final a in upcoming) {
                      final d = a.scheduledAt;
                      if (DateTime(d.year, d.month, d.day) == day) {
                        widget.onOpen(a);
                        return;
                      }
                    }
                  },
                ),
                const SizedBox(height: 16),
              ],
              AppSegmented<AppointmentTab>(
                segments: [
                  AppSegment(
                    value: AppointmentTab.upcoming,
                    label: 'Yaklaşan',
                    count: '${upcoming.length}',
                  ),
                  AppSegment(
                    value: AppointmentTab.past,
                    label: 'Geçmiş',
                    count: '${past.length}',
                  ),
                ],
                selected: _tab,
                onChanged: (t) => setState(() => _tab = t),
              ),
              const SizedBox(height: 16),
              if (_tab == AppointmentTab.upcoming) ...[
                if (upcoming.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 12),
                    child: Text('Yaklaşan randevun yok.'),
                  )
                else
                  for (final (i, item) in upcoming.indexed)
                    _UpcomingCard(
                      item: item,
                      highlighted: i == 0,
                      relative: today == null
                          ? null
                          : AppointmentListView.relativeDay(
                              item.scheduledAt,
                              today,
                            ),
                      questionCount: i == 0 ? widget.nextQuestionCount : null,
                      onTap: () => widget.onOpen(item),
                    ),
                const SizedBox(height: 12),
                Eyebrow('Son geçenler'),
                const SizedBox(height: 12),
                if (past.isEmpty)
                  Text('Geçmiş randevun yok.', style: theme.bodyMedium)
                else
                  _PastList(
                    items: past.take(3).toList(),
                    onOpen: widget.onOpen,
                  ),
              ] else if (past.isEmpty)
                Text('Geçmiş randevun yok.', style: theme.bodyMedium)
              else
                _PastList(items: past, onOpen: widget.onOpen),
            ],
          ),
        Positioned(
          right: 20,
          bottom: 20,
          // Boş durumda düğme zaten "Randevu ekle" diyor: yazı iki kez çıkmasın.
          child: isEmpty
              ? FloatingActionButton(
                  tooltip: 'Randevu ekle',
                  onPressed: widget.onAdd,
                  child: const Icon(Icons.add),
                )
              : FloatingActionButton.extended(
                  tooltip: 'Randevu ekle',
                  onPressed: widget.onAdd,
                  icon: const Icon(Icons.add),
                  label: const Text('Randevu ekle'),
                ),
        ),
      ],
    );
  }
}

class _UpcomingCard extends StatelessWidget {
  const _UpcomingCard({
    required this.item,
    required this.highlighted,
    required this.relative,
    required this.questionCount,
    required this.onTap,
  });

  final Appointment item;
  final bool highlighted;
  final String? relative;
  final int? questionCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final doctor = item.doctorName?.trim() ?? '';
    final location = item.location?.trim() ?? '';
    final timeLine = [
      formatAppointmentTime(item.scheduledAt),
      if (doctor.isNotEmpty) doctor,
      if (!highlighted && doctor.isEmpty && location.isNotEmpty) location,
    ].join(' · ');
    final count = questionCount ?? 0;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        tone: highlighted ? AppCardTone.sky : AppCardTone.plain,
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DateBox(date: item.scheduledAt),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (relative case final r?)
                            Text(r, style: theme.labelMedium),
                          AppointmentStatusBadge(
                            status: item.status,
                            onTinted: highlighted,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(item.title, style: theme.titleLarge),
                      const SizedBox(height: 2),
                      Text(timeLine, style: theme.bodyMedium),
                      if (highlighted && location.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.place_outlined,
                              size: 16,
                              color: AppColors.muted,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(location, style: theme.bodySmall),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            if (highlighted && count > 0) ...[
              const SizedBox(height: 12),
              const Divider(height: 1),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.help_outline, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text('$count soru hazır', style: theme.titleSmall),
                  ),
                  const Icon(Icons.chevron_right, color: AppColors.muted),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PastList extends StatelessWidget {
  const _PastList({required this.items, required this.onOpen});

  final List<Appointment> items;
  final void Function(Appointment) onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (final (i, item) in items.indexed) ...[
            if (i > 0) const Divider(height: 1),
            InkWell(
              onTap: () => onOpen(item),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    DateBox(date: item.scheduledAt, dim: true, compact: true),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.title,
                            style: theme.titleMedium?.copyWith(
                              color: item.status == AppointmentStatus.cancelled
                                  ? AppColors.muted
                                  : null,
                            ),
                          ),
                          if (_detail(item) case final d?)
                            Text(d, style: theme.bodySmall),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    AppointmentStatusBadge(status: item.status),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  static String? _detail(Appointment a) {
    final doctor = a.doctorName?.trim() ?? '';
    if (doctor.isNotEmpty) return doctor;
    final location = a.location?.trim() ?? '';
    return location.isEmpty ? null : location;
  }
}
