import 'package:flutter/material.dart';

import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/icon_badge.dart';
import '../domain/pregnancy.dart';

/// Gebelik takibini sonlandırmadan önce sorar. Ek açıklama istemez.
///
/// YT9 (PNG 22): diyalog yerine alt sayfa; metinler ve dönüş değerleri aynı.
/// "Doğum gerçekleşti" için [PregnancyStatus.completed], "Takibi sonlandır"
/// için [PregnancyStatus.ended] döner; vazgeçilirse `null`.
Future<PregnancyStatus?> askEndPregnancy(BuildContext context) {
  return showModalBottomSheet<PregnancyStatus>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (sheetContext) {
      final theme = Theme.of(sheetContext).textTheme;
      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Align(
                alignment: Alignment.centerLeft,
                child: IconBadge(
                  icon: Icons.child_friendly_outlined,
                  tone: IconBadgeTone.peach,
                  large: true,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Gebelik takibini sonlandırmak istiyor musun?',
                style: theme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                'İstediğin zaman yeni bir takip başlatabilirsin.',
                style: theme.bodyMedium,
              ),
              const SizedBox(height: 20),
              AppButton(
                label: 'Doğum gerçekleşti',
                onPressed: () =>
                    Navigator.of(sheetContext).pop(PregnancyStatus.completed),
              ),
              const SizedBox(height: 8),
              AppButton(
                label: 'Takibi sonlandır',
                variant: AppButtonVariant.secondary,
                onPressed: () =>
                    Navigator.of(sheetContext).pop(PregnancyStatus.ended),
              ),
              const SizedBox(height: 4),
              AppButton(
                label: 'Vazgeç',
                variant: AppButtonVariant.text,
                onPressed: () => Navigator.of(sheetContext).pop(),
              ),
            ],
          ),
        ),
      );
    },
  );
}
