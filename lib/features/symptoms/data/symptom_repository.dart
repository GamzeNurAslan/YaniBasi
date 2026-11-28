import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../domain/symptom_input.dart';
import '../domain/symptom_log.dart';

class SymptomRepository {
  SymptomRepository(this._client);

  final SupabaseClient _client;

  static const _table = 'symptom_logs';
  static const _columns = 'id, symptom, severity, logged_at, note';

  /// En yeni kayıt önce; en fazla [limit] kayıt.
  Future<List<SymptomLog>> list({int limit = 100}) => guardSupabase(() async {
    final rows = await _client.rest
        .from(_table)
        .select(_columns)
        .order('logged_at', ascending: false)
        .limit(limit);
    return rows.map(SymptomLog.fromJson).toList();
  });

  /// `user_id` gönderilmez: DB varsayılanı `auth.uid()` doldurur.
  Future<void> create({
    required String pregnancyId,
    required SymptomInput input,
  }) => guardSupabase(() async {
    await _client.rest.from(_table).insert({
      ...toWriteJson(input),
      'pregnancy_id': pregnancyId,
    });
  });

  Future<void> delete(String id) => guardSupabase(() async {
    final rows = await _client.rest
        .from(_table)
        .delete()
        .eq('id', id)
        .select('id');
    // RLS yüzünden hiçbir satır silinmediyse sessizce başarı dönmez.
    if (rows.isEmpty) throw const UnauthorizedFailure();
  });

  /// Insert gövdesi. id, user_id, pregnancy_id, created_at, updated_at
  /// GÖNDERİLMEZ.
  @visibleForTesting
  static Map<String, dynamic> toWriteJson(SymptomInput input) {
    final note = input.note?.trim();
    return {
      'symptom': input.symptom.dbValue,
      'severity': input.severity,
      'logged_at': input.loggedAt.toUtc().toIso8601String(),
      'note': note == null || note.isEmpty ? null : note,
    };
  }
}

final symptomRepositoryProvider = Provider<SymptomRepository>(
  (ref) => SymptomRepository(ref.watch(supabaseClientProvider)),
);
