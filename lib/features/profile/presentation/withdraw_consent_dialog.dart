import 'package:flutter/material.dart';

/// Rızayı geri almadan önce sorar; onaylanırsa `true` döner.
Future<bool> confirmWithdrawConsent(BuildContext context) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Rızanı geri almak istiyor musun?'),
      content: const Text(
        'Rızanı geri alırsan uygulamayı kullanmaya devam etmek için '
        'yeniden onay vermen gerekir.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('Vazgeç'),
        ),
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: const Text('Rızamı geri al'),
        ),
      ],
    ),
  );
  return confirmed == true;
}
