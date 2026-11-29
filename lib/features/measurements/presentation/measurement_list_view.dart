import 'package:flutter/material.dart';

import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/icon_badge.dart';
import '../../content/domain/disclaimers.dart';
import '../domain/measurement.dart';
import '../domain/measurement_series.dart';
import '../domain/measurement_type.dart';
import 'measurement_format.dart';

/// Ölçüm listesinin saf görünümü; veri çekme ve yönlendirme içermez.
class MeasurementListView extends StatelessWidget {
  const MeasurementListView({
    super.key,
    required this.items,
    required this.selectedType,
    required this.selectedRange,
    required this.onTypeChanged,
    required this.onRangeChanged,
    required this.onAdd,
    required this.onEdit,
    required this.onDelete,
    this.chart,
  });

  final List<Measurement> items;
  final MeasurementType? selectedType;
  final MeasurementRange selectedRange;
  final void Function(MeasurementType?) onTypeChanged;
  final void Function(MeasurementRange) onRangeChanged;
  final VoidCallback onAdd;
  final void Function(Measurement) onEdit;
  final Future<void> Function(Measurement) onDelete;
  final Widget? chart;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Stack(
        children: [
          // Çipler ve grafik listeyle birlikte kayar: küçük ekranda ve büyük
          // yazı ölçeğinde (1,3) sabit başlık sığmayıp taşıyordu (GC6.1).
          CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.all(20),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _TypeChips(
                        selectedType: selectedType,
                        onChanged: onTypeChanged,
                      ),
                      const SizedBox(height: 16),
                      _RangeChips(
                        selectedRange: selectedRange,
                        onChanged: onRangeChanged,
                      ),
                    ],
                  ),
                ),
              ),
              if (chart != null)
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                  sliver: SliverToBoxAdapter(child: chart),
                ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 96),
                sliver: items.isEmpty
                    ? SliverToBoxAdapter(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const SizedBox(height: 24),
                            // Varsayılan filtrede (bütün türler, son 30 gün) kayıt
                            // yoksa ilk kullanım; aksi hâlde seçim boş.
                            if (selectedType == null &&
                                selectedRange == MeasurementRange.last30Days)
                              EmptyState(
                                message:
                                    'Henüz ölçüm eklemedin. İlk ölçümünü eklemek '
                                    'için + düğmesine dokun.',
                                actionLabel: 'Ölçüm ekle',
                                onAction: onAdd,
                              )
                            else
                              const EmptyState(
                                message: 'Bu aralıkta ölçüm yok.',
                              ),
                            const SizedBox(height: 24),
                            const Text(Disclaimers.measurements),
                          ],
                        ),
                      )
                    : SliverList.separated(
                        itemCount: items.length + 1,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          if (index == items.length) {
                            return const Padding(
                              padding: EdgeInsets.only(top: 4),
                              child: Text(Disclaimers.measurements),
                            );
                          }

                          return _MeasurementTile(
                            item: items[index],
                            onEdit: onEdit,
                            onDelete: onDelete,
                          );
                        },
                      ),
              ),
            ],
          ),
          Positioned(
            right: 20,
            bottom: 20,
            child: FloatingActionButton(
              tooltip: 'Ölçüm ekle',
              onPressed: onAdd,
              child: const Icon(Icons.add),
            ),
          ),
        ],
      ),
    );
  }
}

class _TypeChips extends StatelessWidget {
  const _TypeChips({required this.selectedType, required this.onChanged});

  final MeasurementType? selectedType;
  final void Function(MeasurementType?) onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        ChoiceChip(
          label: const Text('Tümü'),
          selected: selectedType == null,
          onSelected: (selected) {
            if (selected) onChanged(null);
          },
        ),
        for (final type in MeasurementType.values)
          ChoiceChip(
            label: Text(type.label),
            selected: selectedType == type,
            onSelected: (selected) {
              if (selected) onChanged(type);
            },
          ),
      ],
    );
  }
}

class _RangeChips extends StatelessWidget {
  const _RangeChips({required this.selectedRange, required this.onChanged});

  final MeasurementRange selectedRange;
  final void Function(MeasurementRange) onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final range in MeasurementRange.values)
          ChoiceChip(
            label: Text(range.label),
            selected: selectedRange == range,
            onSelected: (selected) {
              if (selected) onChanged(range);
            },
          ),
      ],
    );
  }
}

class _MeasurementTile extends StatelessWidget {
  const _MeasurementTile({
    required this.item,
    required this.onEdit,
    required this.onDelete,
  });

  final Measurement item;
  final void Function(Measurement) onEdit;
  final Future<void> Function(Measurement) onDelete;

  @override
  Widget build(BuildContext context) {
    final note = item.note?.trim();

    final subtitle = note == null || note.isEmpty
        ? formatMeasuredAt(item.measuredAt)
        : '${formatMeasuredAt(item.measuredAt)}\n$note';

    return AppCard(
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        leading: IconBadge(
          icon: _iconFor(item.type),
          color: Theme.of(context).colorScheme.surfaceContainerHigh,
        ),
        title: Text(
          formatMeasurementValue(item),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        subtitle: Text(subtitle),
        onTap: () => onEdit(item),
        trailing: PopupMenuButton<_MeasurementAction>(
          tooltip: 'İşlemler',
          onSelected: (action) {
            switch (action) {
              case _MeasurementAction.edit:
                onEdit(item);
              case _MeasurementAction.delete:
                _confirmDelete(context);
            }
          },
          itemBuilder: (context) => const [
            PopupMenuItem(
              value: _MeasurementAction.edit,
              child: Text('Düzenle'),
            ),
            PopupMenuItem(value: _MeasurementAction.delete, child: Text('Sil')),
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
          title: const Text('Bu ölçümü silmek istiyor musun?'),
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

  IconData _iconFor(MeasurementType type) {
    return switch (type) {
      MeasurementType.weight => Icons.monitor_weight_outlined,
      MeasurementType.bloodPressure => Icons.favorite_border,
      MeasurementType.pulse => Icons.speed_outlined,
      MeasurementType.bloodGlucose => Icons.water_drop_outlined,
    };
  }
}

enum _MeasurementAction { edit, delete }
