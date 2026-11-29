import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/info_banner.dart';
import '../domain/local_models.dart';

/// Doğum planı: kendi tercihlerini seç ve not al. Tıbbi öneri içermez.
class BirthPlanView extends StatefulWidget {
  const BirthPlanView({
    super.key,
    required this.plan,
    required this.onChoose,
    required this.onSaveNote,
  });

  final BirthPlan plan;

  /// `option == null` seçimi kaldırır.
  final void Function(String key, String? option) onChoose;
  final void Function(String note) onSaveNote;

  static const note =
      'Bu plan yalnızca senin notundur ve bu telefonda tutulur. Doğum '
      'ekibiyle konuşarak netleştir.';

  @override
  State<BirthPlanView> createState() => _BirthPlanViewState();
}

class _BirthPlanViewState extends State<BirthPlanView> {
  late final _note = TextEditingController(text: widget.plan.note);

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final plan = widget.plan;
    const total = 5;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          AppCard(
            color: AppColors.butter,
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${plan.answered}/$total cevaplandı',
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(100),
                  child: LinearProgressIndicator(
                    value: plan.answered / total,
                    minHeight: 8,
                    backgroundColor: theme.colorScheme.surface,
                  ),
                ),
              ],
            ),
          ),
          for (final q in BirthPlan.questions) ...[
            const SizedBox(height: 16),
            AppCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(q.title, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final option in q.options)
                        ChoiceChip(
                          label: Text(option),
                          selected: plan.choices[q.key] == option,
                          onSelected: (selected) =>
                              widget.onChoose(q.key, selected ? option : null),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          AppCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Notlarım', style: theme.textTheme.titleMedium),
                const SizedBox(height: 12),
                AppTextField(
                  label: 'Eklemek istediklerin',
                  controller: _note,
                  maxLines: 4,
                  maxLength: BirthPlan.maxNote,
                ),
                const SizedBox(height: 12),
                AppButton(
                  label: 'Notu kaydet',
                  variant: AppButtonVariant.secondary,
                  onPressed: () => widget.onSaveNote(_note.text),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const InfoBanner(text: BirthPlanView.note),
        ],
      ),
    );
  }
}
