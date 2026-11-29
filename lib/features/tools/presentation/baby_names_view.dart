import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/eyebrow.dart';
import '../domain/local_models.dart';

/// Bebek ismi listesi: ekle, favori yap, sil. Yalnızca bu telefonda tutulur.
class BabyNamesView extends StatefulWidget {
  const BabyNamesView({
    super.key,
    required this.names,
    required this.onAdd,
    required this.onToggleFavorite,
    required this.onRemove,
  });

  /// Gösterim sırasıyla (favoriler önce).
  final List<BabyName> names;
  final void Function(String name) onAdd;
  final void Function(String name) onToggleFavorite;
  final void Function(String name) onRemove;

  @override
  State<BabyNamesView> createState() => _BabyNamesViewState();
}

class _BabyNamesViewState extends State<BabyNamesView> {
  final _name = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _add() {
    final text = _name.text.trim();
    if (text.isEmpty) return;
    widget.onAdd(text);
    _name.clear();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                label: 'İsim ekle',
                controller: _name,
                maxLength: BabyNamesState.maxLength,
                textInputAction: TextInputAction.done,
              ),
              const SizedBox(height: 12),
              AppButton(label: 'Ekle', onPressed: _add),
            ],
          ),
          const SizedBox(height: 24),
          if (widget.names.isEmpty)
            const SizedBox(
              height: 280,
              child: EmptyState(
                message: 'Henüz isim eklemedin. Aklına gelenleri yaz.',
                icon: Icons.child_care_outlined,
              ),
            )
          else
            // PNG 39: "Favoriler" ve "Diğer adaylar" ayrı listeler.
            for (final (title, list) in [
              (
                'Favoriler',
                [
                  for (final n in widget.names)
                    if (n.favorite) n,
                ],
              ),
              (
                'Diğer adaylar',
                [
                  for (final n in widget.names)
                    if (!n.favorite) n,
                ],
              ),
            ])
              if (list.isNotEmpty) ...[
                Eyebrow(title),
                const SizedBox(height: 8),
                AppCard(
                  padding: const EdgeInsets.fromLTRB(16, 4, 4, 4),
                  child: Column(
                    children: [
                      for (final (i, item) in list.indexed) ...[
                        if (i > 0) const Divider(height: 1),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                item.name,
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontFamily: 'Fraunces',
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ),
                            // Uygulamadaki tek dolgulu ikon: seçili durumu
                            // anlatır (plan YT6.2).
                            IconButton(
                              tooltip: item.favorite
                                  ? '${item.name} favoriden çıkar'
                                  : '${item.name} favori yap',
                              onPressed: () =>
                                  widget.onToggleFavorite(item.name),
                              icon: Icon(
                                item.favorite ? Icons.star : Icons.star_border,
                                color: item.favorite
                                    ? AppColors.clay
                                    : AppColors.muted,
                              ),
                            ),
                            IconButton(
                              tooltip: '${item.name} ismini sil',
                              onPressed: () => widget.onRemove(item.name),
                              icon: const Icon(Icons.delete_outline),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
        ],
      ),
    );
  }
}
