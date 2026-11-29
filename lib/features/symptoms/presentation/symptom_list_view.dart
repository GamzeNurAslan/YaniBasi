import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/icon_badge.dart';
import '../../content/domain/disclaimers.dart';
import '../domain/symptom_log.dart';
import '../domain/symptom_validators.dart';

/// Belirti günlüğü listesinin saf görünümü; veri çekme ve yönlendirme içermez.
class SymptomListView extends StatelessWidget {
  const SymptomListView({
    super.key,
    required this.items,
    required this.onAdd,
    required this.onDelete,
  });

  final List<SymptomLog> items;
  final VoidCallback onAdd;
  final Future<void> Function(SymptomLog) onDelete;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Stack(
        children: [
          items.isEmpty
              ? ListView(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 96),
                  children: [
                    EmptyState(
                      message:
                          'Henüz belirti kaydı eklemedin. Eklemek için + '
                          'düğmesine dokun.',
                      actionLabel: 'Belirti ekle',
                      onAction: onAdd,
                    ),
                    const SizedBox(height: 24),
                    const Text(Disclaimers.symptoms),
                  ],
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 96),
                  itemCount: items.length + 1,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    if (index == items.length) {
                      return const Padding(
                        padding: EdgeInsets.only(top: 4),
                        child: Text(Disclaimers.symptoms),
                      );
                    }
                    return _SymptomTile(item: items[index], onDelete: onDelete);
                  },
                ),
          Positioned(
            right: 20,
            bottom: 20,
            child: FloatingActionButton(
              tooltip: 'Belirti ekle',
              onPressed: onAdd,
              child: const Icon(Icons.add),
            ),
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
    final note = item.note?.trim();
    final when = DateFormat('d MMM HH:mm', 'tr_TR').format(item.loggedAt);
    final lines = [
      '${item.severity}/5 · ${severityLabel(item.severity)} · $when',
      if (note != null && note.isNotEmpty) note,
    ];

    return AppCard(
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: IconBadge(
          icon: Icons.edit_note_outlined,
          color: Theme.of(context).colorScheme.surfaceContainerHigh,
        ),
        title: Text(
          item.symptom.label,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        subtitle: Text(lines.join('\n')),
        trailing: PopupMenuButton<_SymptomAction>(
          tooltip: 'İşlemler',
          onSelected: (_) => _confirmDelete(context),
          itemBuilder: (context) => const [
            PopupMenuItem(value: _SymptomAction.delete, child: Text('Sil')),
          ],
        ),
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
