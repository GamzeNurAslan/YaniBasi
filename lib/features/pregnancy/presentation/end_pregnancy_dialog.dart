import 'package:flutter/material.dart';

import '../domain/pregnancy.dart';

/// Gebelik takibini sonlandırmadan önce sorar. Ek açıklama istemez.
///
/// "Doğum gerçekleşti" için [PregnancyStatus.completed], "Takibi sonlandır"
/// için [PregnancyStatus.ended] döner; vazgeçilirse `null`.
Future<PregnancyStatus?> askEndPregnancy(BuildContext context) {
  return showDialog<PregnancyStatus>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Gebelik takibini sonlandırmak istiyor musun?'),
      content: const Text('İstediğin zaman yeni bir takip başlatabilirsin.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: const Text('Vazgeç'),
        ),
        TextButton(
          onPressed: () =>
              Navigator.of(dialogContext).pop(PregnancyStatus.completed),
          child: const Text('Doğum gerçekleşti'),
        ),
        TextButton(
          onPressed: () =>
              Navigator.of(dialogContext).pop(PregnancyStatus.ended),
          child: const Text('Takibi sonlandır'),
        ),
      ],
    ),
  );
}
