import 'dart:async';

import 'package:yanibasi_app/core/errors/app_failure.dart';
import 'package:yanibasi_app/features/measurements/data/measurement_repository.dart';
import 'package:yanibasi_app/features/measurements/domain/measurement.dart';
import 'package:yanibasi_app/features/measurements/domain/measurement_input.dart';
import 'package:yanibasi_app/features/measurements/domain/measurement_type.dart';

class FakeMeasurementRepository implements MeasurementRepository {
  FakeMeasurementRepository({List<Measurement>? items}) : items = [...?items];

  /// Bellekteki kayıtlar; sıralama `list` içinde yapılır.
  final List<Measurement> items;

  int listCalls = 0;
  int fetchCalls = 0;
  int createCalls = 0;
  int updateCalls = 0;
  int deleteCalls = 0;

  Object? errorToThrow;
  Completer<void>? gate;

  MeasurementType? lastType;
  DateTime? lastFrom;
  DateTime? lastTo;
  int? lastLimit;
  String? lastPregnancyId;
  MeasurementInput? lastInput;
  String? lastId;

  int _nextId = 1;

  Future<void> _run() async {
    final bekle = gate;
    if (bekle != null) await bekle.future;
    final hata = errorToThrow;
    if (hata != null) throw hata;
  }

  @override
  Future<List<Measurement>> list({
    MeasurementType? type,
    DateTime? from,
    DateTime? to,
    int limit = 100,
  }) async {
    listCalls++;
    lastType = type;
    lastFrom = from;
    lastTo = to;
    lastLimit = limit;
    await _run();
    final result =
        items
            .where((m) => type == null || m.type == type)
            .where((m) => from == null || !m.measuredAt.isBefore(from))
            .where((m) => to == null || !m.measuredAt.isAfter(to))
            .toList()
          ..sort((a, b) => b.measuredAt.compareTo(a.measuredAt));
    return result.take(limit).toList();
  }

  @override
  Future<Measurement?> fetch(String id) async {
    fetchCalls++;
    lastId = id;
    await _run();
    for (final m in items) {
      if (m.id == id) return m;
    }
    return null;
  }

  @override
  Future<void> create({
    required String pregnancyId,
    required MeasurementInput input,
  }) async {
    createCalls++;
    lastPregnancyId = pregnancyId;
    lastInput = input;
    await _run();
    items.add(_fromInput('m${_nextId++}', pregnancyId, input));
  }

  /// Aktarılmış Health Connect kimlikleri; gerçek kısıt gibi tekrarı reddeder.
  final Set<String> importedIds = {};
  int importCalls = 0;
  DateTime? lastImportedFrom;

  @override
  Future<Set<String>> importedExternalIds({required DateTime from}) async {
    lastImportedFrom = from;
    await _run();
    return {...importedIds};
  }

  @override
  Future<bool> importFromHealthConnect({
    required String pregnancyId,
    required MeasurementInput input,
    required String externalId,
  }) async {
    importCalls++;
    lastPregnancyId = pregnancyId;
    lastInput = input;
    await _run();
    if (!importedIds.add(externalId)) return false;
    items.add(_fromInput('m${_nextId++}', pregnancyId, input));
    return true;
  }

  @override
  Future<void> update({
    required String id,
    required MeasurementInput input,
  }) async {
    updateCalls++;
    lastId = id;
    lastInput = input;
    await _run();
    final index = items.indexWhere((m) => m.id == id);
    if (index < 0) throw const UnauthorizedFailure();
    items[index] = _fromInput(id, items[index].pregnancyId, input);
  }

  @override
  Future<void> delete(String id) async {
    deleteCalls++;
    lastId = id;
    await _run();
    final before = items.length;
    items.removeWhere((m) => m.id == id);
    if (items.length == before) throw const UnauthorizedFailure();
  }

  /// Gerçek repository ile aynı gövdeden üretilir: türe ait olmayan değerler düşer.
  Measurement _fromInput(
    String id,
    String pregnancyId,
    MeasurementInput input,
  ) => Measurement.fromJson({
    ...MeasurementRepository.toWriteJson(input),
    'id': id,
    'pregnancy_id': pregnancyId,
  });
}
