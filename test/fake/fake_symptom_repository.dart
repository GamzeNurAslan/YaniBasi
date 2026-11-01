import 'dart:async';

import 'package:yanibasi_app/core/errors/app_failure.dart';
import 'package:yanibasi_app/features/symptoms/data/symptom_repository.dart';
import 'package:yanibasi_app/features/symptoms/domain/symptom_input.dart';
import 'package:yanibasi_app/features/symptoms/domain/symptom_log.dart';

class FakeSymptomRepository implements SymptomRepository {
  FakeSymptomRepository({List<SymptomLog>? items}) : items = [...?items];

  /// Bellekteki kayıtlar; sıralama `list` içinde yapılır.
  final List<SymptomLog> items;

  int listCalls = 0;
  int createCalls = 0;
  int deleteCalls = 0;

  Object? errorToThrow;
  Completer<void>? gate;

  String? lastPregnancyId;
  SymptomInput? lastInput;
  String? lastId;

  int _nextId = 1;

  Future<void> _run() async {
    final bekle = gate;
    if (bekle != null) await bekle.future;
    final hata = errorToThrow;
    if (hata != null) throw hata;
  }

  @override
  Future<List<SymptomLog>> list({int limit = 100}) async {
    listCalls++;
    await _run();
    final result = [...items]..sort((a, b) => b.loggedAt.compareTo(a.loggedAt));
    return result.take(limit).toList();
  }

  @override
  Future<void> create({
    required String pregnancyId,
    required SymptomInput input,
  }) async {
    createCalls++;
    lastPregnancyId = pregnancyId;
    lastInput = input;
    await _run();
    // Gerçek gövdeden üretilir: UTC yazılır, yerel okunur.
    items.add(
      SymptomLog.fromJson({
        ...SymptomRepository.toWriteJson(input),
        'id': 's${_nextId++}',
      }),
    );
  }

  @override
  Future<void> delete(String id) async {
    deleteCalls++;
    lastId = id;
    await _run();
    final index = items.indexWhere((s) => s.id == id);
    // Gerçek repository gibi: satır yoksa (veya RLS gizliyorsa) sessiz başarı yok.
    if (index < 0) throw const UnauthorizedFailure();
    items.removeAt(index);
  }
}
