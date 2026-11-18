import 'package:flutter/material.dart';

/// Kaydedilmemiş değişiklik varken geri tuşunu onaya bağlar
/// ([ekran-akislari §2.3](../../../docs/ui/ekran-akislari.md)).
///
/// Geri dönülecek bir ekran yoksa (ör. ilk kullanım formu) karışmaz.
class UnsavedChangesScope extends StatelessWidget {
  const UnsavedChangesScope({
    super.key,
    required this.hasChanges,
    required this.child,
  });

  final bool hasChanges;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final canGoBack = ModalRoute.of(context)?.canPop ?? false;
    return PopScope(
      canPop: !hasChanges || !canGoBack,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final leave = await confirmDiscardChanges(context);
        if (leave && context.mounted) Navigator.of(context).pop();
      },
      child: child,
    );
  }
}

/// "Değişiklikler kaydedilmesin mi?" onayı; çıkılacaksa `true`.
Future<bool> confirmDiscardChanges(BuildContext context) async {
  final leave = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Değişiklikler kaydedilmesin mi?'),
      content: const Text('Yaptığın değişiklikler kaybolacak.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('Vazgeç'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: const Text('Kaydetmeden çık'),
        ),
      ],
    ),
  );
  return leave ?? false;
}
