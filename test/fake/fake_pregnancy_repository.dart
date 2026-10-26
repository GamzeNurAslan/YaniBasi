import 'dart:async';

import 'package:yanibasi_app/core/errors/app_failure.dart';
import 'package:yanibasi_app/features/pregnancy/data/pregnancy_repository.dart';
import 'package:yanibasi_app/features/pregnancy/domain/pregnancy.dart';

class FakePregnancyRepository implements PregnancyRepository {
  FakePregnancyRepository({this.active});

  Pregnancy? active;

  int fetchCalls = 0;
  int createCalls = 0;
  int updateCalls = 0;
  int endCalls = 0;

  Object? errorToThrow;
  Completer<void>? gate;

  DateTime? lastLmpDate;
  DateTime? lastDoctorDueDate;
  PregnancyStatus? lastEndStatus;
  DateTime? lastEndedOn;

  int _nextId = 1;

  Future<void> _run() async {
    final bekle = gate;
    if (bekle != null) await bekle.future;
    final hata = errorToThrow;
    if (hata != null) throw hata;
  }

  @override
  Future<Pregnancy?> fetchActive() async {
    fetchCalls++;
    await _run();
    return active;
  }

  @override
  Future<void> create({DateTime? lmpDate, DateTime? doctorDueDate}) async {
    createCalls++;
    lastLmpDate = lmpDate;
    lastDoctorDueDate = doctorDueDate;
    await _run();
    if (active != null) {
      throw const ConflictFailure('Zaten aktif bir gebelik kaydın var.');
    }
    active = Pregnancy(
      id: 'p${_nextId++}',
      status: PregnancyStatus.active,
      lmpDate: lmpDate,
      doctorDueDate: doctorDueDate,
    );
  }

  @override
  Future<void> updateDates({
    required String id,
    DateTime? lmpDate,
    DateTime? doctorDueDate,
  }) async {
    updateCalls++;
    lastLmpDate = lmpDate;
    lastDoctorDueDate = doctorDueDate;
    await _run();
    final p = active;
    if (p == null || p.id != id) throw const UnauthorizedFailure();
    active = Pregnancy(
      id: p.id,
      status: p.status,
      lmpDate: lmpDate,
      doctorDueDate: doctorDueDate,
    );
  }

  @override
  Future<void> end({
    required String id,
    required PregnancyStatus status,
    required DateTime endedOn,
  }) async {
    if (status == PregnancyStatus.active) {
      throw ArgumentError.value(status, 'status');
    }
    endCalls++;
    lastEndStatus = status;
    lastEndedOn = endedOn;
    await _run();
    final p = active;
    if (p == null || p.id != id) throw const UnauthorizedFailure();
    active = null; // aktif kayıt kalmadı
  }
}
