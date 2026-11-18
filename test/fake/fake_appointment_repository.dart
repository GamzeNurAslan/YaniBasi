import 'dart:async';

import 'package:yanibasi_app/core/errors/app_failure.dart';
import 'package:yanibasi_app/features/appointments/data/appointment_repository.dart';
import 'package:yanibasi_app/features/appointments/domain/appointment.dart';

class FakeAppointmentRepository implements AppointmentRepository {
  FakeAppointmentRepository({List<Appointment>? items}) : items = [...?items];

  /// Bellekteki kayıtlar; sıralama liste metotlarında yapılır.
  final List<Appointment> items;

  int listUpcomingCalls = 0;
  int listPastCalls = 0;
  int listInRangeCalls = 0;
  int fetchCalls = 0;
  int createCalls = 0;
  int updateCalls = 0;
  int setStatusCalls = 0;
  int deleteCalls = 0;

  Object? errorToThrow;
  Completer<void>? gate;

  DateTime? lastNow;
  DateTime? lastFrom;
  DateTime? lastTo;
  int? lastLimit;
  String? lastId;
  AppointmentInput? lastInput;
  AppointmentStatus? lastStatus;

  int _nextId = 1;

  Future<void> _run() async {
    final bekle = gate;
    if (bekle != null) await bekle.future;
    final hata = errorToThrow;
    if (hata != null) throw hata;
  }

  @override
  Future<List<Appointment>> listUpcoming({
    required DateTime now,
    int limit = 100,
  }) async {
    listUpcomingCalls++;
    lastNow = now;
    lastLimit = limit;
    await _run();
    final result = items.where((a) => !a.scheduledAt.isBefore(now)).toList()
      ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
    return result.take(limit).toList();
  }

  @override
  Future<List<Appointment>> listPast({
    required DateTime now,
    int limit = 50,
  }) async {
    listPastCalls++;
    lastNow = now;
    lastLimit = limit;
    await _run();
    final result = items.where((a) => a.scheduledAt.isBefore(now)).toList()
      ..sort((a, b) => b.scheduledAt.compareTo(a.scheduledAt));
    return result.take(limit).toList();
  }

  @override
  Future<List<Appointment>> listInRange({
    required DateTime from,
    required DateTime to,
    int limit = 100,
  }) async {
    listInRangeCalls++;
    lastFrom = from;
    lastTo = to;
    lastLimit = limit;
    await _run();
    final result =
        items
            .where(
              (a) =>
                  !a.scheduledAt.isBefore(from) && !a.scheduledAt.isAfter(to),
            )
            .toList()
          ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
    return result.take(limit).toList();
  }

  @override
  Future<Appointment?> fetch(String id) async {
    fetchCalls++;
    lastId = id;
    await _run();
    for (final a in items) {
      if (a.id == id) return a;
    }
    return null;
  }

  @override
  Future<String> create(AppointmentInput input) async {
    createCalls++;
    lastInput = input;
    await _run();
    final id = 'a${_nextId++}';
    items.add(_fromInput(id, input));
    return id;
  }

  @override
  Future<void> update({
    required String id,
    required AppointmentInput input,
  }) async {
    updateCalls++;
    lastId = id;
    lastInput = input;
    await _run();
    items[_indexOf(id)] = _fromInput(id, input);
  }

  @override
  Future<void> setStatus({
    required String id,
    required AppointmentStatus status,
  }) async {
    setStatusCalls++;
    lastId = id;
    lastStatus = status;
    await _run();
    final index = _indexOf(id);
    final a = items[index];
    items[index] = Appointment(
      id: a.id,
      pregnancyId: a.pregnancyId,
      title: a.title,
      scheduledAt: a.scheduledAt,
      status: status,
      doctorName: a.doctorName,
      location: a.location,
      notes: a.notes,
      reminderOffsetMinutes: a.reminderOffsetMinutes,
    );
  }

  @override
  Future<void> delete(String id) async {
    deleteCalls++;
    lastId = id;
    await _run();
    items.removeAt(_indexOf(id));
  }

  /// Gerçek repository gibi: satır yoksa (veya RLS gizliyorsa) sessiz başarı yok.
  int _indexOf(String id) {
    final index = items.indexWhere((a) => a.id == id);
    if (index < 0) throw const UnauthorizedFailure();
    return index;
  }

  /// Gerçek gövdeden üretilir: UTC yazılır, yerel okunur.
  Appointment _fromInput(String id, AppointmentInput input) =>
      Appointment.fromJson({...input.toWriteJson(), 'id': id});
}
