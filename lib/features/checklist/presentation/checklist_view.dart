import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_segmented.dart';
import '../../../core/widgets/icon_badge.dart';
import '../domain/checklist.dart';

/// Hazırlık listesinin saf görünümü; veri çekme ve yönlendirme içermez.
///
/// İyimser işaretleme: dokunulan madde hemen işaretlenir, [onToggle] hata
/// fırlatırsa işaret geri alınır ve mesaj gösterilir.
class ChecklistView extends StatefulWidget {
  const ChecklistView({
    super.key,
    required this.entries,
    required this.groupTitles,
    required this.onToggle,
  });

  final List<ChecklistEntry> entries;

  /// Grup anahtarı → başlık, gösterim sırasıyla.
  final Map<String, String> groupTitles;
  final Future<void> Function(String key, bool done) onToggle;

  @override
  State<ChecklistView> createState() => _ChecklistViewState();
}

class _ChecklistViewState extends State<ChecklistView> {
  static const _otherGroup = '__diger__';

  /// Sunucu verisi gelene kadar gösterilen yerel işaretler.
  final Map<String, bool> _local = {};
  final Set<String> _pending = {};

  /// Bölümlü kontrolde seçili kategori; `null` iken ilk kategori.
  String? _selectedGroup;

  /// "Yalnızca eksikleri göster"; kalıcı değil (devir-ve-kararlar §3.3-2).
  bool _onlyMissing = false;

  @override
  void didUpdateWidget(ChecklistView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.entries, widget.entries)) {
      _local.removeWhere((key, _) => !_pending.contains(key));
    }
  }

  bool _isDone(ChecklistEntry entry) => _local[entry.key] ?? entry.isDone;

  Future<void> _toggle(ChecklistEntry entry, bool done) async {
    if (_pending.contains(entry.key)) return;
    setState(() {
      _pending.add(entry.key);
      _local[entry.key] = done;
    });
    try {
      await widget.onToggle(entry.key, done);
    } catch (_) {
      if (!mounted) return;
      setState(() => _local.remove(entry.key));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kaydedilemedi, tekrar dene.')),
      );
    } finally {
      _pending.remove(entry.key);
    }
  }

  @override
  Widget build(BuildContext context) {
    final entries = widget.entries;
    final done = entries.where(_isDone).length;
    final total = entries.length;

    final byGroup = <String, List<ChecklistEntry>>{};
    for (final entry in entries) {
      final group = widget.groupTitles.containsKey(entry.group)
          ? entry.group
          : _otherGroup;
      byGroup.putIfAbsent(group, () => []).add(entry);
    }
    final titles = {...widget.groupTitles, _otherGroup: 'Diğer'};
    final groups = [
      for (final g in titles.keys)
        if (byGroup.containsKey(g)) g,
    ];
    final selected = groups.contains(_selectedGroup)
        ? _selectedGroup
        : (groups.isEmpty ? null : groups.first);
    final visible = selected == null
        ? const <ChecklistEntry>[]
        : [
            for (final e in byGroup[selected]!)
              if (!_onlyMissing || !_isDone(e)) e,
          ];

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        AppCard(
          tone: AppCardTone.honey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const IconBadge(
                    icon: Icons.luggage_outlined,
                    tone: IconBadgeTone.dark,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      '$done/$total hazır',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TweenAnimationBuilder<double>(
                tween: Tween(end: total == 0 ? 0 : done / total),
                duration: const Duration(milliseconds: 400),
                curve: Curves.easeOut,
                builder: (context, value, _) => LinearProgressIndicator(
                  value: value,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(999),
                  color: AppColors.deep,
                  backgroundColor: AppColors.deep.withValues(alpha: 0.12),
                ),
              ),
            ],
          ),
        ),
        if (groups.isNotEmpty) ...[
          const SizedBox(height: 16),
          // YT5.F1 (PNG 11): kategoriler bölümlü kontrolde, her biri kendi
          // sayacıyla; altta yalnızca seçili kategorinin maddeleri.
          ...[
            AppSegmented<String>(
              segments: [
                for (final g in groups)
                  AppSegment(
                    value: g,
                    label: titles[g]!,
                    count:
                        '${byGroup[g]!.where(_isDone).length}/'
                        '${byGroup[g]!.length}',
                  ),
              ],
              selected: selected!,
              onChanged: (g) => setState(() => _selectedGroup = g),
            ),
            const SizedBox(height: 4),
          ],
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Yalnızca eksikleri göster'),
            value: _onlyMissing,
            onChanged: (v) => setState(() => _onlyMissing = v),
          ),
          const SizedBox(height: 8),
          if (visible.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text(
                'Bu kategoride eksik kalmadı.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            )
          else
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  for (final (i, entry) in visible.indexed) ...[
                    if (i > 0) const Divider(),
                    CheckboxListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                      ),
                      controlAffinity: ListTileControlAffinity.leading,
                      title: Text(
                        entry.title,
                        style: _isDone(entry)
                            ? Theme.of(context).textTheme.bodyLarge?.copyWith(
                                color: AppColors.muted,
                                decoration: TextDecoration.lineThrough,
                                decorationColor: AppColors.pebble,
                              )
                            : Theme.of(context).textTheme.titleMedium,
                      ),
                      value: _isDone(entry),
                      onChanged: (value) => _toggle(entry, value ?? false),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ],
    );
  }
}
