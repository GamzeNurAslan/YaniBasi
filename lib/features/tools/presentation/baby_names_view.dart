import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/empty_state.dart';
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
          AppCard(
            color: AppColors.peach,
            padding: const EdgeInsets.all(20),
            child: Column(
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
          ),
          const SizedBox(height: 16),
          if (widget.names.isEmpty)
            const SizedBox(
              height: 280,
              child: EmptyState(
                message: 'Henüz isim eklemedin. Aklına gelenleri yaz.',
                icon: Icons.child_care_outlined,
              ),
            )
          else
            for (final item in widget.names)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: AppCard(
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.name,
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                      IconButton(
                        tooltip: item.favorite
                            ? '${item.name} favoriden çıkar'
                            : '${item.name} favori yap',
                        onPressed: () => widget.onToggleFavorite(item.name),
                        icon: Icon(
                          item.favorite
                              ? Icons.favorite
                              : Icons.favorite_border,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      IconButton(
                        tooltip: '${item.name} ismini sil',
                        onPressed: () => widget.onRemove(item.name),
                        icon: const Icon(Icons.delete_outline),
                      ),
                    ],
                  ),
                ),
              ),
        ],
      ),
    );
  }
}
