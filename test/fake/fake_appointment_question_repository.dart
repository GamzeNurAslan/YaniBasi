import 'dart:async';

import 'package:yanibasi_app/core/errors/app_failure.dart';
import 'package:yanibasi_app/features/appointments/data/appointment_question_repository.dart';
import 'package:yanibasi_app/features/appointments/domain/appointment_question.dart';

class FakeAppointmentQuestionRepository
    implements AppointmentQuestionRepository {
  FakeAppointmentQuestionRepository({List<AppointmentQuestion>? items})
    : items = [...?items];

  /// Bellekteki kayıtlar; sıralama `list` içinde yapılır.
  final List<AppointmentQuestion> items;

  int listCalls = 0;
  int addCalls = 0;
  int updateTextCalls = 0;
  int updateAnswerNoteCalls = 0;
  int setAskedCalls = 0;
  int reorderCalls = 0;
  int deleteCalls = 0;

  Object? errorToThrow;
  Completer<void>? gate;

  String? lastAppointmentId;
  String? lastId;
  List<String>? lastOrder;

  int _nextId = 1;

  Future<void> _run() async {
    final bekle = gate;
    if (bekle != null) await bekle.future;
    final hata = errorToThrow;
    if (hata != null) throw hata;
  }

  @override
  Future<List<AppointmentQuestion>> list(String appointmentId) async {
    listCalls++;
    lastAppointmentId = appointmentId;
    await _run();
    // `sort` kararlıdır: aynı `position` ekleme sırasında kalır.
    final result = items.where((q) => q.appointmentId == appointmentId).toList()
      ..sort((a, b) => a.position.compareTo(b.position));
    return result;
  }

  @override
  Future<void> add({
    required String appointmentId,
    required String question,
  }) async {
    addCalls++;
    lastAppointmentId = appointmentId;
    await _run();
    final positions = items
        .where((q) => q.appointmentId == appointmentId)
        .map((q) => q.position);
    final position = positions.isEmpty
        ? 0
        : positions.reduce((a, b) => a > b ? a : b) + 1;
    items.add(
      AppointmentQuestion(
        id: 'q${_nextId++}',
        appointmentId: appointmentId,
        question: question,
        isAsked: false,
        position: position,
      ),
    );
  }

  @override
  Future<void> updateText({
    required String id,
    required String question,
  }) async {
    updateTextCalls++;
    await _replace(id, (q) => _copy(q, question: question));
  }

  @override
  Future<void> updateAnswerNote({
    required String id,
    required String? answerNote,
  }) async {
    updateAnswerNoteCalls++;
    await _replace(id, (q) => _copy(q, answerNote: () => answerNote));
  }

  @override
  Future<void> setAsked({required String id, required bool isAsked}) async {
    setAskedCalls++;
    await _replace(id, (q) => _copy(q, isAsked: isAsked));
  }

  @override
  Future<void> reorder(List<String> orderedIds) async {
    reorderCalls++;
    lastOrder = [...orderedIds];
    for (var i = 0; i < orderedIds.length; i++) {
      await _replace(orderedIds[i], (q) => _copy(q, position: i));
    }
  }

  @override
  Future<void> delete(String id) async {
    deleteCalls++;
    lastId = id;
    await _run();
    items.removeAt(_indexOf(id));
  }

  Future<void> _replace(
    String id,
    AppointmentQuestion Function(AppointmentQuestion) change,
  ) async {
    lastId = id;
    await _run();
    final index = _indexOf(id);
    items[index] = change(items[index]);
  }

  /// Gerçek repository gibi: satır yoksa (veya RLS gizliyorsa) sessiz başarı yok.
  int _indexOf(String id) {
    final index = items.indexWhere((q) => q.id == id);
    if (index < 0) throw const UnauthorizedFailure();
    return index;
  }

  AppointmentQuestion _copy(
    AppointmentQuestion q, {
    String? question,
    String? Function()? answerNote,
    bool? isAsked,
    int? position,
  }) => AppointmentQuestion(
    id: q.id,
    appointmentId: q.appointmentId,
    question: question ?? q.question,
    answerNote: answerNote == null ? q.answerNote : answerNote(),
    isAsked: isAsked ?? q.isAsked,
    position: position ?? q.position,
  );
}
