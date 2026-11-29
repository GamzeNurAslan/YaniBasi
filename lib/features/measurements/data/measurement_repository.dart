import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../domain/measurement.dart';
import '../domain/measurement_input.dart';
import '../domain/measurement_type.dart';

class MeasurementRepository {
  MeasurementRepository(this._client);

  final SupabaseClient _client;

  static const _table = 'health_measurements';
  static const _columns =
      'id, pregnancy_id, type, measured_at, weight_kg, systolic_mmhg, '
      'diastolic_mmhg, pulse_bpm, glucose_mg_dl, glucose_context, note';

  /// En yeni ölçüm önce; en fazla [limit] kayıt.
  Future<List<Measurement>> list({
    MeasurementType? type,
    DateTime? from,
    DateTime? to,
    int limit = 100,
  }) => guardSupabase(() async {
    var query = _client.rest.from(_table).select(_columns);
    if (type != null) query = query.eq('type', type.dbValue);
    if (from != null) {
      query = query.gte('measured_at', from.toUtc().toIso8601String());
    }
    if (to != null) {
      query = query.lte('measured_at', to.toUtc().toIso8601String());
    }
    final rows = await query
        .order('measured_at', ascending: false)
        .limit(limit);
    return rows.map(Measurement.fromJson).toList();
  });

  /// Tek kayıt; yoksa veya RLS gizliyorsa `null`.
  Future<Measurement?> fetch(String id) => guardSupabase(() async {
    final row = await _client.rest
        .from(_table)
        .select(_columns)
        .eq('id', id)
        .maybeSingle();
    return row == null ? null : Measurement.fromJson(row);
  });

  /// `user_id` gönderilmez: DB varsayılanı `auth.uid()` doldurur.
  Future<void> create({
    required String pregnancyId,
    required MeasurementInput input,
  }) => guardSupabase(() async {
    await _client.rest.from(_table).insert({
      ...toWriteJson(input),
      'pregnancy_id': pregnancyId,
    });
  });

  /// Health Connect'ten gelen bir kaydı ekler. Aynı kayıt ([externalId]) bu
  /// kullanıcıda zaten varsa veritabanı kısıtı reddeder ve `false` döner;
  /// eklendiyse `true`.
  Future<bool> importFromHealthConnect({
    required String pregnancyId,
    required MeasurementInput input,
    required String externalId,
  }) async {
    try {
      await guardSupabase(() async {
        await _client.rest.from(_table).insert({
          ...toWriteJson(input),
          'pregnancy_id': pregnancyId,
          'source': healthConnectSource,
          'external_id': externalId,
        });
      });
      return true;
    } on ConflictFailure {
      return false;
    }
  }

  /// `source` kolonundaki değer (migration ile aynı).
  static const healthConnectSource = 'health_connect';

  /// [from]'dan beri bu kullanıcıya aktarılmış Health Connect kayıt
  /// kimlikleri (BT7.H4: ekranda "zaten eklendi" göstermek için). Yalnızca
  /// kimlik okunur, değer okunmaz.
  Future<Set<String>> importedExternalIds({required DateTime from}) =>
      guardSupabase(() async {
        final rows = await _client.rest
            .from(_table)
            .select('external_id')
            .eq('source', healthConnectSource)
            .gte('measured_at', from.toUtc().toIso8601String())
            .order('measured_at', ascending: false)
            .limit(1000);
        return {for (final row in rows) row['external_id'] as String};
      });

  Future<void> update({required String id, required MeasurementInput input}) =>
      guardSupabase(() async {
        final rows = await _client.rest
            .from(_table)
            .update(toWriteJson(input))
            .eq('id', id)
            .select('id');
        // RLS yüzünden hiçbir satır güncellenmediyse sessizce başarı dönmez.
        if (rows.isEmpty) throw const UnauthorizedFailure();
      });

  Future<void> delete(String id) => guardSupabase(() async {
    final rows = await _client.rest
        .from(_table)
        .delete()
        .eq('id', id)
        .select('id');
    if (rows.isEmpty) throw const UnauthorizedFailure();
  });

  /// Insert/update gövdesi. Türe ait olmayan değer kolonları açıkça `null`
  /// gönderilir; tür değişirse eski değer kalmaz. id, user_id, pregnancy_id,
  /// created_at, updated_at GÖNDERİLMEZ. source ve external_id de
  /// gönderilmez: düzenleme kaydın kaynağını değiştirmez.
  @visibleForTesting
  static Map<String, dynamic> toWriteJson(MeasurementInput input) {
    final type = input.type;
    return {
      'type': type.dbValue,
      'measured_at': input.measuredAt.toUtc().toIso8601String(),
      'weight_kg': type == MeasurementType.weight ? input.weightKg : null,
      'systolic_mmhg': type == MeasurementType.bloodPressure
          ? input.systolicMmhg
          : null,
      'diastolic_mmhg': type == MeasurementType.bloodPressure
          ? input.diastolicMmhg
          : null,
      'pulse_bpm':
          type == MeasurementType.pulse || type == MeasurementType.bloodPressure
          ? input.pulseBpm
          : null,
      'glucose_mg_dl': type == MeasurementType.bloodGlucose
          ? input.glucoseMgDl
          : null,
      'glucose_context': type == MeasurementType.bloodGlucose
          ? input.glucoseContext?.dbValue
          : null,
      'note': input.note,
    };
  }
}

final measurementRepositoryProvider = Provider<MeasurementRepository>(
  (ref) => MeasurementRepository(ref.watch(supabaseClientProvider)),
);
