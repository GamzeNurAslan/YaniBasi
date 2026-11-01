import 'dart:async';

import 'package:yanibasi_app/features/checklist/data/checklist_repository.dart';
import 'package:yanibasi_app/features/checklist/domain/checklist.dart';

class FakeChecklistRepository implements ChecklistRepository {
  FakeChecklistRepository({
    required this.template,
    Map<String, Set<String>>? completed,
  }) : completed = {
         for (final e in (completed ?? const {}).entries) e.key: {...e.value},
       };

  final ChecklistTemplate template;

  /// Gebelik kimliği → işaretli madde anahtarları.
  final Map<String, Set<String>> completed;

  int fetchCalls = 0;
  int markCalls = 0;
  int unmarkCalls = 0;

  Object? errorToThrow;
  Completer<void>? gate;

  String? lastPregnancyId;
  String? lastItemKey;

  Future<void> _run() async {
    final bekle = gate;
    if (bekle != null) await bekle.future;
    final hata = errorToThrow;
    if (hata != null) throw hata;
  }

  @override
  Future<ChecklistTemplate> loadTemplate() async => template;

  @override
  Future<Set<String>> fetchCompletedKeys(String pregnancyId) async {
    fetchCalls++;
    lastPregnancyId = pregnancyId;
    await _run();
    return {...?completed[pregnancyId]};
  }

  @override
  Future<void> mark({
    required String pregnancyId,
    required String itemKey,
  }) async {
    markCalls++;
    lastPregnancyId = pregnancyId;
    lastItemKey = itemKey;
    await _run();
    // Gerçek repository gibi: ikinci işaret hata vermez.
    completed.putIfAbsent(pregnancyId, () => {}).add(itemKey);
  }

  @override
  Future<void> unmark({
    required String pregnancyId,
    required String itemKey,
  }) async {
    unmarkCalls++;
    lastPregnancyId = pregnancyId;
    lastItemKey = itemKey;
    await _run();
    completed[pregnancyId]?.remove(itemKey);
  }
}
