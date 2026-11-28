import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../domain/appointment_question.dart';

class AppointmentQuestionRepository {
  AppointmentQuestionRepository(this._client);

  final SupabaseClient _client;

  static const _table = 'appointment_questions';
  static const _columns =
      'id, appointment_id, question, answer_note, is_asked, position';

  /// Bir randevunun soruları, `position` artan.
  Future<List<AppointmentQuestion>> list(String appointmentId) =>
      guardSupabase(() async {
        final rows = await _client.rest
            .from(_table)
            .select(_columns)
            .eq('appointment_id', appointmentId)
            .order('position', ascending: true)
            .order('created_at', ascending: true)
            .limit(200);
        return rows.map(AppointmentQuestion.fromJson).toList();
      });

  /// Soruyu sona ekler: `position` = mevcut en büyük + 1 (ilk soru 0).
  /// `user_id` gönderilmez; başkasının randevusuna bağlanma bileşik FK ile
  /// reddedilir.
  Future<void> add({required String appointmentId, required String question}) =>
      guardSupabase(() async {
        final last = await _client.rest
            .from(_table)
            .select('position')
            .eq('appointment_id', appointmentId)
            .order('position', ascending: false)
            .limit(1)
            .maybeSingle();
        final position = last == null ? 0 : (last['position'] as int) + 1;
        await _client.rest.from(_table).insert({
          'appointment_id': appointmentId,
          'question': question,
          'position': position,
        });
      });

  Future<void> updateText({required String id, required String question}) =>
      _updateOwn(id, {'question': question});

  /// `null` notu temizler.
  Future<void> updateAnswerNote({
    required String id,
    required String? answerNote,
  }) => _updateOwn(id, {'answer_note': answerNote});

  Future<void> setAsked({required String id, required bool isAsked}) =>
      _updateOwn(id, {'is_asked': isAsked});

  /// Her sorunun `position`'ı listedeki indeksi olur. Tek tek güncellenir;
  /// biri başarısız olursa öncekiler güncellenmiş kalır, ekran yeniden okur.
  Future<void> reorder(List<String> orderedIds) async {
    for (var i = 0; i < orderedIds.length; i++) {
      await _updateOwn(orderedIds[i], {'position': i});
    }
  }

  Future<void> delete(String id) => guardSupabase(() async {
    final rows = await _client.rest
        .from(_table)
        .delete()
        .eq('id', id)
        .select('id');
    if (rows.isEmpty) throw const UnauthorizedFailure();
  });

  Future<void> _updateOwn(String id, Map<String, dynamic> values) =>
      guardSupabase(() async {
        final rows = await _client.rest
            .from(_table)
            .update(values)
            .eq('id', id)
            .select('id');
        // RLS yüzünden hiçbir satır güncellenmediyse sessizce başarı dönmez.
        if (rows.isEmpty) throw const UnauthorizedFailure();
      });
}

final appointmentQuestionRepositoryProvider =
    Provider<AppointmentQuestionRepository>(
      (ref) => AppointmentQuestionRepository(ref.watch(supabaseClientProvider)),
    );
