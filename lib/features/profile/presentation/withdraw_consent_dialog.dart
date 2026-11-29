import 'package:flutter/material.dart';

import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/icon_badge.dart';

/// Rızayı geri almadan önce sorar; onaylanırsa `true` döner.
///
/// YT9 (PNG 23): diyalog kalır; ikon kutusu, başlık, metin; düğmeler alt alta:
/// "Rızamı geri al" (tehlike) üstte, "Vazgeç" (ana) altta. Dönüş değeri aynı.
Future<bool> confirmWithdrawConsent(BuildContext context) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      icon: const IconBadge(
        icon: Icons.shield_outlined,
        tone: IconBadgeTone.sand,
        large: true,
      ),
      iconPadding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
      title: const Text('Rızanı geri almak istiyor musun?'),
      content: const Text(
        'Rızanı geri alırsan uygulamayı kullanmaya devam etmek için '
        'yeniden onay vermen gerekir.',
      ),
      actionsOverflowDirection: VerticalDirection.down,
      actions: [
        SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppButton(
                label: 'Rızamı geri al',
                variant: AppButtonVariant.danger,
                onPressed: () => Navigator.of(dialogContext).pop(true),
              ),
              const SizedBox(height: 8),
              AppButton(
                label: 'Vazgeç',
                onPressed: () => Navigator.of(dialogContext).pop(false),
              ),
            ],
          ),
        ),
      ],
    ),
  );
  return confirmed == true;
}
