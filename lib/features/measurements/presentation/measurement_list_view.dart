import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/disclaimer_text.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/eyebrow.dart';
import '../../../core/widgets/icon_badge.dart';
import '../../content/domain/disclaimers.dart';
import '../domain/measurement.dart';
import '../domain/measurement_series.dart';
import '../domain/measurement_type.dart';
import 'day_label.dart';
import 'measurement_format.dart';

/// Ölçüm listesinin saf görünümü; veri çekme ve yönlendirme içermez.
///
/// Yeni tasarım (PNG 13): kayıtlar güne göre gruplu ("Bugün", "Dün · 28
/// Kasım", sonra tarih). Gruplama için bugünü [now] verir (screen,
/// `clockProvider`). Değerler renksiz ve yorumsuz.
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
    this.header,
    this.now,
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

  /// Listenin üstünde, kayan başlık (sekme başlığı ve bölümlü kontrol).
  final Widget? header;

  /// Gün gruplamasının "bugün"ü; `null` ise her grup tarihle yazılır.
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final groups = groupByDay(items, (m) => m.measuredAt);
    return SafeArea(
      child: Stack(
        children: [
          // Çipler ve grafik listeyle birlikte kayar: küçük ekranda ve büyük
          // yazı ölçeğinde (1,3) sabit başlık sığmayıp taşıyordu (GC6.1).
          CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (header case final h?) ...[
                        h,
                        const SizedBox(height: 16),
                      ],
                      _TypeChips(
                        selectedType: selectedType,
                        onChanged: onTypeChanged,
                      ),
                      const SizedBox(height: 12),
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
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                  sliver: SliverToBoxAdapter(child: chart),
                ),
              SliverPadding(
                // FAB son satırı örtmesin (plan §5.5-6).
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 112),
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
                            const DisclaimerText(Disclaimers.measurements),
                          ],
                        ),
                      )
                    : SliverList.list(
                        children: [
                          for (final (day, list) in groups) ...[
                            Padding(
                              padding: const EdgeInsets.only(
                                top: 20,
                                bottom: 8,
                              ),
                              child: Eyebrow(_dayLabel(day)),
                            ),
                            AppCard(
                              padding: EdgeInsets.zero,
                              child: Column(
                                children: [
                                  for (final (i, item) in list.indexed) ...[
                                    if (i > 0) const Divider(),
                                    _MeasurementTile(
                                      item: item,
                                      onEdit: onEdit,
                                      onDelete: onDelete,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                          const SizedBox(height: 16),
                          const DisclaimerText(Disclaimers.measurements),
                        ],
                      ),
              ),
            ],
          ),
          Positioned(
            right: 20,
            bottom: 20,
            // Boşken boş durumun kendi düğmesi var: aynı yazı iki kez çıkmasın.
            child: items.isEmpty
                ? FloatingActionButton(
                    tooltip: 'Ölçüm ekle',
                    onPressed: onAdd,
                    child: const Icon(Icons.add),
                  )
                : FloatingActionButton.extended(
                    tooltip: 'Ölçüm ekle',
                    onPressed: onAdd,
                    icon: const Icon(Icons.add),
                    label: const Text('Ölçüm ekle'),
                  ),
          ),
        ],
      ),
    );
  }

  String _dayLabel(DateTime day) => trackingDayLabel(day, now);
}

class _TypeChips extends StatelessWidget {
  const _TypeChips({required this.selectedType, required this.onChanged});

  final MeasurementType? selectedType;
  final void Function(MeasurementType?) onChanged;

  @override
  Widget build(BuildContext context) {
    // Yatay kayar (PNG 13).
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          ChoiceChip(
            label: const Text('Tümü'),
            selected: selectedType == null,
            onSelected: (selected) {
              if (selected) onChanged(null);
            },
          ),
          for (final type in MeasurementType.values) ...[
            const SizedBox(width: 8),
            ChoiceChip(
              label: Text(type.label),
              selected: selectedType == type,
              onSelected: (selected) {
                if (selected) onChanged(type);
              },
            ),
          ],
        ],
      ),
    );
  }
}

class _RangeChips extends StatelessWidget {
  const _RangeChips({required this.selectedRange, required this.onChanged});

  final MeasurementRange selectedRange;
  final void Function(MeasurementRange) onChanged;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final (i, range) in MeasurementRange.values.indexed) ...[
            if (i > 0) const SizedBox(width: 8),
            ChoiceChip(
              label: Text(range.label),
              selected: selectedRange == range,
              onSelected: (selected) {
                if (selected) onChanged(range);
              },
            ),
          ],
        ],
      ),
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
    final theme = Theme.of(context);
    final note = item.note?.trim();
    final hasNote = note != null && note.isNotEmpty;
    final time = DateFormat('HH:mm', 'tr_TR').format(item.measuredAt);

    return InkWell(
      onTap: () => onEdit(item),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
        child: Row(
          children: [
            IconBadge(icon: _iconFor(item.type)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.type.label, style: theme.textTheme.titleMedium),
                  Text(
                    hasNote ? '$time · Not var' : time,
                    style: theme.textTheme.bodySmall,
                  ),
                  // Değer başlığın altında: "120/80 mmHg · nabız 72" gibi uzun
                  // değerler 360 dp / 1,3 ölçekte sağa sığmıyor. Mevcut biçim
                  // tek metin kalır ("66,5 kg"; testler ve ekran okuyucu).
                  const SizedBox(height: 2),
                  Text(
                    formatMeasurementValue(item),
                    // Hizalı rakam (tabular) virgülü açıyor ("64 , 2"); yok.
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: AppColors.deep,
                    ),
                  ),
                  if (hasNote)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(note, style: theme.textTheme.bodySmall),
                    ),
                ],
              ),
            ),
            PopupMenuButton<_MeasurementAction>(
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
                PopupMenuItem(
                  value: _MeasurementAction.delete,
                  child: Text('Sil'),
                ),
              ],
            ),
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

  /// Tür ikonları (plan YT7).
  IconData _iconFor(MeasurementType type) {
    return switch (type) {
      MeasurementType.weight => Icons.monitor_weight_outlined,
      MeasurementType.bloodPressure => Icons.speed_outlined,
      MeasurementType.pulse => Icons.favorite_outline,
      MeasurementType.bloodGlucose => Icons.water_drop_outlined,
    };
  }
}

enum _MeasurementAction { edit, delete }
