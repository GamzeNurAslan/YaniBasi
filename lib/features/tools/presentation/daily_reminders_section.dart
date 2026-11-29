import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/app_card.dart';
import '../domain/daily_reminders.dart';

/// YT10 (PNG 34): su kartındaki anahtar + "Hatırlat / Sonraki" satırları,
/// vitamin kartı ve sessiz saatler satırı. Saf görünüm; ayarlar ve kayıt
/// parametreyle gelir.
class WaterReminderRows extends StatelessWidget {
  const WaterReminderRows({
    super.key,
    required this.settings,
    required this.now,
    required this.onChanged,
  });

  final DailyReminderSettings settings;
  final DateTime now;
  final ValueChanged<DailyReminderSettings> onChanged;

  static String intervalLabel(int hours) =>
      hours == 1 ? 'saatte bir' : '$hours saatte bir';

  Future<void> _edit(BuildContext context) async {
    final result = await showModalBottomSheet<DailyReminderSettings>(
      context: context,
      showDragHandle: true,
      builder: (_) => _WaterSheet(initial: settings),
    );
    if (result != null) onChanged(result);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final next = nextWaterReminder(settings, now);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text('Su hatırlatması', style: theme.titleSmall),
          value: settings.waterOn,
          onChanged: (v) => onChanged(settings.copyWith(waterOn: v)),
        ),
        if (settings.waterOn) ...[
          const Divider(height: 1),
          _Line(
            label: 'Hatırlat',
            value:
                '${settings.waterStart.label}–${settings.waterEnd.label} · '
                '${intervalLabel(settings.waterIntervalHours)}',
            onTap: () => _edit(context),
          ),
          _Line(label: 'Sonraki', value: next?.label ?? '—'),
        ],
      ],
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.label, required this.value, this.onTap});

  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Expanded(child: Text(label, style: theme.bodyMedium)),
            Text(value, style: theme.titleSmall),
            if (onTap != null) ...[
              const SizedBox(width: 4),
              const Icon(Icons.chevron_right, color: AppColors.muted, size: 20),
            ],
          ],
        ),
      ),
    );
  }
}

Future<ClockTime?> _pickTime(BuildContext context, ClockTime initial) async {
  final picked = await showTimePicker(
    context: context,
    initialTime: TimeOfDay(hour: initial.hour, minute: initial.minute),
  );
  return picked == null ? null : ClockTime(picked.hour, picked.minute);
}

class _WaterSheet extends StatefulWidget {
  const _WaterSheet({required this.initial});

  final DailyReminderSettings initial;

  @override
  State<_WaterSheet> createState() => _WaterSheetState();
}

class _WaterSheetState extends State<_WaterSheet> {
  late var _s = widget.initial;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final invalid = _s.waterEnd.minutes < _s.waterStart.minutes;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Su hatırlatması', style: theme.titleLarge),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () async {
                      final t = await _pickTime(context, _s.waterStart);
                      if (t != null) {
                        setState(() => _s = _s.copyWith(waterStart: t));
                      }
                    },
                    child: Text('Başlangıç ${_s.waterStart.label}'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () async {
                      final t = await _pickTime(context, _s.waterEnd);
                      if (t != null) {
                        setState(() => _s = _s.copyWith(waterEnd: t));
                      }
                    },
                    child: Text('Bitiş ${_s.waterEnd.label}'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text('Aralık', style: theme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final h in DailyReminderSettings.intervals)
                  ChoiceChip(
                    label: Text(WaterReminderRows.intervalLabel(h)),
                    selected: _s.waterIntervalHours == h,
                    onSelected: (_) =>
                        setState(() => _s = _s.copyWith(waterIntervalHours: h)),
                  ),
              ],
            ),
            if (invalid) ...[
              const SizedBox(height: 8),
              Text(
                'Bitiş saati başlangıçtan önce olamaz.',
                style: theme.bodySmall?.copyWith(color: AppColors.error),
              ),
            ],
            const SizedBox(height: 16),
            FilledButton(
              onPressed: invalid ? null : () => Navigator.of(context).pop(_s),
              child: const Text('Tamam'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Vitamin kartı: anahtar, saat, "Bugün aldım" ve 7 günlük şerit.
/// Alınmayan gün "–" (kırmızı yok).
class VitaminCard extends StatelessWidget {
  const VitaminCard({
    super.key,
    required this.settings,
    required this.log,
    required this.today,
    required this.onChanged,
    required this.onToggleToday,
  });

  final DailyReminderSettings settings;
  final VitaminLog log;
  final DateTime today;
  final ValueChanged<DailyReminderSettings> onChanged;
  final VoidCallback onToggleToday;

  static const weekdays = ['Pt', 'Sa', 'Ça', 'Pe', 'Cu', 'Ct', 'Pz'];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final takenToday = log.takenOn(VitaminLog.dayKey(today));
    return AppCard(
      tone: AppCardTone.honey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('Vitamin', style: theme.titleLarge),
            value: settings.vitaminOn,
            onChanged: (v) => onChanged(settings.copyWith(vitaminOn: v)),
          ),
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () async {
                    final t = await _pickTime(context, settings.vitaminAt);
                    if (t != null) onChanged(settings.copyWith(vitaminAt: t));
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      'Her gün ${settings.vitaminAt.label}',
                      style: theme.titleSmall,
                    ),
                  ),
                ),
              ),
              FilledButton.tonalIcon(
                // Temada düğmeler tam genişlik; satır içinde kendi boyunda.
                style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
                onPressed: onToggleToday,
                icon: Icon(takenToday ? Icons.check : Icons.add),
                label: Text(takenToday ? 'Alındı' : 'Bugün aldım'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (final d in log.last7(today))
                Expanded(
                  child: Semantics(
                    container: true,
                    label:
                        '${weekdays[d.day.weekday - 1]}, '
                        '${d.taken ? 'alındı' : 'alınmadı'}',
                    excludeSemantics: true,
                    child: Column(
                      children: [
                        Text(
                          weekdays[d.day.weekday - 1],
                          style: theme.labelSmall,
                        ),
                        const SizedBox(height: 4),
                        Container(
                          height: 32,
                          margin: const EdgeInsets.symmetric(horizontal: 2),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: d.taken
                                ? AppColors.white
                                : AppColors.white.withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(8),
                            border: d.day == today
                                ? Border.all(color: AppColors.clay, width: 1.5)
                                : null,
                          ),
                          child: d.taken
                              ? const Icon(Icons.check, size: 16)
                              : Text('–', style: theme.bodyMedium),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// "Sessiz saatler 22:00 – 08:00 arası bildirim yok".
class QuietHoursRow extends StatelessWidget {
  const QuietHoursRow({
    super.key,
    required this.settings,
    required this.onChanged,
  });

  final DailyReminderSettings settings;
  final ValueChanged<DailyReminderSettings> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    Future<void> edit() async {
      final start = await _pickTime(context, settings.quietStart);
      if (start == null || !context.mounted) return;
      final end = await _pickTime(context, settings.quietEnd);
      if (end == null) return;
      onChanged(settings.copyWith(quietStart: start, quietEnd: end));
    }

    return AppCard(
      onTap: edit,
      child: Row(
        children: [
          const Icon(Icons.bedtime_outlined),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Sessiz saatler', style: theme.titleMedium),
                Text(
                  '${settings.quietStart.label} – ${settings.quietEnd.label} '
                  'arası bildirim yok',
                  style: theme.bodySmall,
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: AppColors.muted),
        ],
      ),
    );
  }
}
