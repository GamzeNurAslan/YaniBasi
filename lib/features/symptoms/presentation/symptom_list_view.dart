import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/disclaimer_text.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/eyebrow.dart';
import '../../../core/widgets/severity_bars.dart';
import '../../content/domain/disclaimers.dart';
import '../../measurements/presentation/day_label.dart';
import '../domain/symptom_log.dart';
import '../domain/symptom_validators.dart';

/// Belirti günlüğü listesinin saf görünümü; veri çekme ve yönlendirme içermez.
///
/// Yeni tasarım (PNG 15): "Son 7 gün" şeridi (gün başına nokta; yorum yok,
/// bugün kil renkte), güne göre gruplu kayıtlar, sağda şiddet çubukları ve
/// kelimesi, not kum zeminli alıntı. Bugünü [now] verir (screen).
class SymptomListView extends StatelessWidget {
  const SymptomListView({
    super.key,
    required this.items,
    required this.onAdd,
    required this.onDelete,
    this.header,
    this.now,
  });

  final List<SymptomLog> items;
  final VoidCallback onAdd;
  final Future<void> Function(SymptomLog) onDelete;

  /// Listenin üstünde, kayan başlık (sekme başlığı ve bölümlü kontrol).
  final Widget? header;
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final head = <Widget>[
      if (header case final h?) ...[h, const SizedBox(height: 16)],
    ];
    return SafeArea(
      child: Stack(
        children: [
          items.isEmpty
              ? ListView(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 112),
                  children: [
                    ...head,
                    const SizedBox(height: 8),
                    EmptyState(
                      message:
                          'Henüz belirti kaydı eklemedin. Eklemek için + '
                          'düğmesine dokun.',
                      actionLabel: 'Belirti ekle',
                      onAction: onAdd,
                    ),
                    const SizedBox(height: 24),
                    const DisclaimerText(Disclaimers.symptoms),
                  ],
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 112),
                  children: [
                    ...head,
                    if (now case final today?)
                      _LastSevenDays(items: items, now: today),
                    for (final (day, list) in groupByDay(
                      items,
                      (s) => s.loggedAt,
                    )) ...[
                      Padding(
                        padding: const EdgeInsets.only(top: 20, bottom: 8),
                        child: Eyebrow(trackingDayLabel(day, now)),
                      ),
                      AppCard(
                        padding: EdgeInsets.zero,
                        child: Column(
                          children: [
                            for (final (i, item) in list.indexed) ...[
                              if (i > 0) const Divider(),
                              _SymptomTile(item: item, onDelete: onDelete),
                            ],
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    const DisclaimerText(Disclaimers.symptoms),
                  ],
                ),
          Positioned(
            right: 20,
            bottom: 20,
            // Boşken boş durumun kendi düğmesi var: aynı yazı iki kez çıkmasın.
            child: items.isEmpty
                ? FloatingActionButton(
                    tooltip: 'Belirti ekle',
                    onPressed: onAdd,
                    child: const Icon(Icons.add),
                  )
                : FloatingActionButton.extended(
                    tooltip: 'Belirti ekle',
                    onPressed: onAdd,
                    icon: const Icon(Icons.add),
                    label: const Text('Belirti ekle'),
                  ),
          ),
        ],
      ),
    );
  }
}

/// Son 7 günde gün başına kayıt sayısı kadar nokta (en fazla 3). Örüntüyü
/// gösterir, yorumlamaz.
class _LastSevenDays extends StatelessWidget {
  const _LastSevenDays({required this.items, required this.now});

  final List<SymptomLog> items;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final today = DateTime(now.year, now.month, now.day);
    final days = [
      for (var i = 6; i >= 0; i--)
        DateTime(today.year, today.month, today.day - i),
    ];
    int countOn(DateTime d) => items.where((s) {
      final t = s.loggedAt;
      return t.year == d.year && t.month == d.month && t.day == d.day;
    }).length;
    final total = days.fold<int>(0, (sum, d) => sum + countOn(d));

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('Son 7 gün', style: theme.textTheme.titleSmall),
              ),
              Text('$total kayıt', style: theme.textTheme.bodySmall),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (final d in days)
                Expanded(
                  child: Column(
                    children: [
                      SizedBox(
                        height: 40,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            for (var i = 0; i < countOn(d).clamp(0, 3); i++)
                              Container(
                                width: 8,
                                height: 8,
                                margin: const EdgeInsets.only(top: 4),
                                decoration: const BoxDecoration(
                                  color: AppColors.deep,
                                  shape: BoxShape.circle,
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        // intl iki harfli gün adını desteklemiyor.
                        const [
                          'Pt',
                          'Sa',
                          'Ça',
                          'Pe',
                          'Cu',
                          'Ct',
                          'Pz',
                        ][d.weekday - 1],
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: d == today ? AppColors.clay : AppColors.muted,
                          fontWeight: d == today ? FontWeight.w700 : null,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SymptomTile extends StatelessWidget {
  const _SymptomTile({required this.item, required this.onDelete});

  final SymptomLog item;
  final Future<void> Function(SymptomLog) onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final note = item.note?.trim();
    final when = DateFormat('d MMM HH:mm', 'tr_TR').format(item.loggedAt);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.symptom.label, style: theme.textTheme.titleMedium),
                Text(
                  '${item.severity}/5 · ${severityLabel(item.severity)} · $when',
                  style: theme.textTheme.bodySmall,
                ),
                if (note != null && note.isNotEmpty)
                  Container(
                    margin: const EdgeInsets.only(top: 8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.paper,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(note, style: theme.textTheme.bodyMedium),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 4, left: 8),
            child: SeverityBars(level: item.severity),
          ),
          PopupMenuButton<_SymptomAction>(
            tooltip: 'İşlemler',
            onSelected: (_) => _confirmDelete(context),
            itemBuilder: (context) => const [
              PopupMenuItem(value: _SymptomAction.delete, child: Text('Sil')),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Bu kaydı silmek istiyor musun?'),
          content: const Text('Bu işlem geri alınamaz.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Vazgeç'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Sil'),
            ),
          ],
        );
      },
    );

    if (confirmed ?? false) {
      await onDelete(item);
    }
  }
}

enum _SymptomAction { delete }
