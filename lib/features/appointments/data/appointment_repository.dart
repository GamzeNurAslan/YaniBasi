import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../domain/appointment.dart';

class AppointmentRepository {
  AppointmentRepository(this._client);

  final SupabaseClient _client;

  static const _table = 'appointments';
  static const _columns =
      'id, pregnancy_id, title, scheduled_at, doctor_name, location, notes, '
      'status, reminder_offset_minutes';

  /// `scheduled_at >= now`, en yakın önce; en fazla [limit] kayıt.
  Future<List<Appointment>> listUpcoming({
    required DateTime now,
    int limit = 100,
  }) => guardSupabase(() async {
    final rows = await _client.rest
        .from(_table)
        .select(_columns)
        .gte('scheduled_at', now.toUtc().toIso8601String())
        .order('scheduled_at', ascending: true)
        .limit(limit);
    return rows.map(Appointment.fromJson).toList();
  });

  /// `scheduled_at < now`, en yeni önce; en fazla [limit] kayıt.
  Future<List<Appointment>> listPast({required DateTime now, int limit = 50}) =>
      guardSupabase(() async {
        final rows = await _client.rest
            .from(_table)
            .select(_columns)
            .lt('scheduled_at', now.toUtc().toIso8601String())
            .order('scheduled_at', ascending: false)
            .limit(limit);
        return rows.map(Appointment.fromJson).toList();
      });

  /// `from`–`to` (ikisi dahil) arasındaki randevular, en eski önce (rapor).
  Future<List<Appointment>> listInRange({
    required DateTime from,
    required DateTime to,
    int limit = 100,
  }) => guardSupabase(() async {
    final rows = await _client.rest
        .from(_table)
        .select(_columns)
        .gte('scheduled_at', from.toUtc().toIso8601String())
        .lte('scheduled_at', to.toUtc().toIso8601String())
        .order('scheduled_at')
        .limit(limit);
    return rows.map(Appointment.fromJson).toList();
  });

  /// Tek kayıt; yoksa veya RLS gizliyorsa `null`.
  Future<Appointment?> fetch(String id) => guardSupabase(() async {
    final row = await _client.rest
        .from(_table)
        .select(_columns)
        .eq('id', id)
        .maybeSingle();
    return row == null ? null : Appointment.fromJson(row);
  });

  /// Yeni randevunun `id`'sini döndürür. `user_id` gönderilmez: DB
  /// varsayılanı `auth.uid()` doldurur. Gebelik `input.pregnancyId`'dir.
  Future<String> create(AppointmentInput input) => guardSupabase(() async {
    final row = await _client.rest
        .from(_table)
        .insert(input.toWriteJson())
        .select('id')
        .single();
    return row['id'] as String;
  });

  Future<void> update({required String id, required AppointmentInput input}) =>
      _updateOwn(id, input.toWriteJson());

  Future<void> setStatus({
    required String id,
    required AppointmentStatus status,
  }) => _updateOwn(id, {'status': status.name});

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

final appointmentRepositoryProvider = Provider<AppointmentRepository>(
  (ref) => AppointmentRepository(ref.watch(supabaseClientProvider)),
);
