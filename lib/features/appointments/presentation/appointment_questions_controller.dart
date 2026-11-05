import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/supabase/supabase_providers.dart';
import '../data/appointment_question_repository.dart';
import '../domain/appointment_question.dart';
import 'appointments_providers.dart';

/// Bir randevunun soruları ve soru işlemleri. Her işlemden sonra liste
/// repository'den yeniden okunur; hata yeniden fırlatılır (ekran gösterir).
class AppointmentQuestionsController
    extends AsyncNotifier<List<AppointmentQuestion>> {
  AppointmentQuestionsController(this.appointmentId);

  final String appointmentId;

  @override
  Future<List<AppointmentQuestion>> build() {
    ref.watch(currentUserIdProvider);
    return ref.watch(appointmentQuestionRepositoryProvider).list(appointmentId);
  }

  AppointmentQuestionRepository get _repo =>
      ref.read(appointmentQuestionRepositoryProvider);

  Future<void> add(String question) => _mutate(
    () => _repo.add(appointmentId: appointmentId, question: question),
  );

  Future<void> editText(String id, String question) =>
      _mutate(() => _repo.updateText(id: id, question: question));

  /// Boş not `null` olarak kaydedilir (notu temizler).
  Future<void> editAnswerNote(String id, String note) => _mutate(
    () =>
        _repo.updateAnswerNote(id: id, answerNote: note.isEmpty ? null : note),
  );

  Future<void> setAsked(String id, bool isAsked) =>
      _mutate(() => _repo.setAsked(id: id, isAsked: isAsked));

  Future<void> delete(String id) => _mutate(() => _repo.delete(id));

  /// Yeni sıra hemen gösterilir (sürükleme geri sıçramaz), sonra doğrulanır.
  Future<void> reorder(List<String> orderedIds) {
    final current = state.value;
    if (current != null) {
      final byId = {for (final q in current) q.id: q};
      state = AsyncData([
        for (final id in orderedIds)
          if (byId[id] != null) byId[id]!,
      ]);
    }
    return _mutate(() => _repo.reorder(orderedIds));
  }

  Future<void> _mutate(Future<void> Function() body) async {
    try {
      await body();
    } finally {
      // Başarısız işlemde de gerçek durum okunur (ör. yarım kalan sıralama).
      if (ref.mounted) {
        final fresh = await AsyncValue.guard(() => _repo.list(appointmentId));
        if (ref.mounted) state = fresh;
      }
      if (ref.mounted) ref.invalidate(appointmentQuestionsProvider);
    }
  }
}

final appointmentQuestionsControllerProvider = AsyncNotifierProvider.autoDispose
    .family<AppointmentQuestionsController, List<AppointmentQuestion>, String>(
      AppointmentQuestionsController.new,
    );
