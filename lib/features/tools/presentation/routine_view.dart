import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/disclaimer_text.dart';
import '../domain/local_models.dart';

/// Günlük rutin: kendi yazdığın maddeleri (ör. vitamin, yürüyüş) her gün işaretle.
class RoutineView extends StatefulWidget {
  const RoutineView({
    super.key,
    required this.items,
    required this.done,
    required this.onToggle,
    required this.onAdd,
    required this.onRemove,
  });

  final List<RoutineItem> items;

  /// Bugün işaretlenenlerin kimlikleri.
  final Set<int> done;
  final void Function(int id) onToggle;
  final void Function(String title) onAdd;
  final void Function(int id) onRemove;

  static const note =
      'Maddeleri sen yazarsın, uygulama ilaç ya da vitamin önermez. '
      'Kullanman gerekenleri doktoruna sor.';

  @override
  State<RoutineView> createState() => _RoutineViewState();
}

class _RoutineViewState extends State<RoutineView> {
  final _title = TextEditingController();

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  void _add() {
    final text = _title.text.trim();
    if (text.isEmpty) return;
    widget.onAdd(text);
    _title.clear();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final items = widget.items;
    final doneCount = items.where((e) => widget.done.contains(e.id)).length;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // PNG 38: bal kartta sayaç ve ilerleme.
          AppCard(
            tone: AppCardTone.honey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  items.isEmpty
                      ? 'Henüz madde eklemedin'
                      : 'Bugün $doneCount/${items.length} tamam',
                  style: theme.textTheme.headlineSmall,
                ),
                if (items.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  LinearProgressIndicator(
                    value: doneCount / items.length,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(999),
                    color: AppColors.deep,
                    backgroundColor: AppColors.deep.withValues(alpha: 0.12),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (items.isNotEmpty)
            AppCard(
              padding: const EdgeInsets.fromLTRB(8, 4, 4, 4),
              child: Column(
                children: [
                  for (final (i, item) in items.indexed) ...[
                    if (i > 0) const Divider(height: 1),
                    Row(
                      children: [
                        Expanded(
                          child: CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            controlAffinity: ListTileControlAffinity.leading,
                            title: Text(item.title),
                            value: widget.done.contains(item.id),
                            onChanged: (_) => widget.onToggle(item.id),
                          ),
                        ),
                        IconButton(
                          tooltip: '${item.title} maddesini sil',
                          onPressed: () => widget.onRemove(item.id),
                          icon: const Icon(Icons.delete_outline),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          const SizedBox(height: 16),
          AppCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextField(
                  label: 'Yeni madde',
                  hint: 'Örn. Yürüyüş',
                  controller: _title,
                  maxLength: RoutineState.maxTitle,
                  textInputAction: TextInputAction.done,
                ),
                const SizedBox(height: 12),
                AppButton(
                  label: 'Ekle',
                  onPressed: items.length >= RoutineState.maxItems
                      ? null
                      : _add,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const DisclaimerText(RoutineView.note),
        ],
      ),
    );
  }
}
