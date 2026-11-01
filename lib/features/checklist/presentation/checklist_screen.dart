import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/async_value_view.dart';
import '../../pregnancy/presentation/active_pregnancy_controller.dart';
import '../data/checklist_repository.dart';
import '../domain/checklist.dart';
import 'checklist_providers.dart';
import 'checklist_view.dart';

/// `/ana-sayfa/hazirlik`: hastane çantası hazırlık listesi.
class ChecklistScreen extends ConsumerWidget {
  const ChecklistScreen({super.key});

  /// Hata fırlatır ki görünüm işareti geri alsın.
  Future<void> _toggle(WidgetRef ref, String key, bool done) async {
    final pregnancy = await ref.read(activePregnancyProvider.future);
    if (pregnancy == null) {
      throw StateError('Aktif gebelik yok');
    }
    final repository = ref.read(checklistRepositoryProvider);
    if (done) {
      await repository.mark(pregnancyId: pregnancy.id, itemKey: key);
    } else {
      await repository.unmark(pregnancyId: pregnancy.id, itemKey: key);
    }
    ref.invalidate(checklistProvider);
    ref.invalidate(checklistProgressProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entries = ref.watch(checklistProvider);
    final groupTitles =
        ref.watch(checklistTemplateProvider).value?.groupTitles ??
        const <String, String>{};

    return Scaffold(
      appBar: AppBar(title: const Text('Hazırlık listesi')),
      body: AsyncValueView<List<ChecklistEntry>>(
        value: entries,
        onRetry: () => ref.invalidate(checklistProvider),
        data: (list) => ChecklistView(
          entries: list,
          groupTitles: groupTitles,
          onToggle: (key, done) => _toggle(ref, key, done),
        ),
      ),
    );
  }
}
