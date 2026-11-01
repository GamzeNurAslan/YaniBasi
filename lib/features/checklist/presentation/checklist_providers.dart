import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/supabase/supabase_providers.dart';
import '../../pregnancy/presentation/active_pregnancy_controller.dart';
import '../data/checklist_repository.dart';
import '../domain/checklist.dart';

/// Uygulamayla gelen şablon; kullanıcıya bağlı değil.
final checklistTemplateProvider = FutureProvider<ChecklistTemplate>(
  (ref) => ref.watch(checklistRepositoryProvider).loadTemplate(),
);

/// Şablon + aktif gebeliğin işaretleri. Aktif gebelik yoksa hepsi işaretsiz.
final checklistProvider = FutureProvider.autoDispose<List<ChecklistEntry>>((
  ref,
) async {
  ref.watch(currentUserIdProvider);
  final template = await ref.watch(checklistTemplateProvider.future);
  final pregnancy = await ref.watch(activePregnancyProvider.future);
  final completed = pregnancy == null
      ? const <String>{}
      : await ref
            .watch(checklistRepositoryProvider)
            .fetchCompletedKeys(pregnancy.id);
  return mergeChecklist(template.items, completed);
});

/// Ana sayfa kartı (G4.2): "12/30 hazır".
final checklistProgressProvider =
    FutureProvider.autoDispose<({int done, int total})>(
      (ref) async => progressOf(await ref.watch(checklistProvider.future)),
    );
