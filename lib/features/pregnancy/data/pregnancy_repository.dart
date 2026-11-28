import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/dates/calendar_date.dart';
import '../../../core/errors/app_failure.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../domain/pregnancy.dart';

class PregnancyRepository {
  PregnancyRepository(this._client);

  final SupabaseClient _client;

  static const _table = 'pregnancies';
  static const _columns = 'id, status, lmp_date, doctor_due_date, ended_on';

  Future<Pregnancy?> fetchActive() => guardSupabase(() async {
    final row = await _client.rest
        .from(_table)
        .select(_columns)
        .eq('status', 'active')
        .maybeSingle();
    return row == null ? null : Pregnancy.fromJson(row);
  });

  /// `user_id` gönderilmez: DB varsayılanı `auth.uid()` doldurur.
  Future<void> create({DateTime? lmpDate, DateTime? doctorDueDate}) async {
    try {
      await guardSupabase(() async {
        await _client.rest.from(_table).insert({
          'lmp_date': CalendarDate.formatOrNull(lmpDate),
          'doctor_due_date': CalendarDate.formatOrNull(doctorDueDate),
        });
      });
    } on ConflictFailure {
      throw const ConflictFailure('Zaten aktif bir gebelik kaydın var.');
    }
  }

  Future<void> updateDates({
    required String id,
    DateTime? lmpDate,
    DateTime? doctorDueDate,
  }) => _update(id, {
    'lmp_date': CalendarDate.formatOrNull(lmpDate),
    'doctor_due_date': CalendarDate.formatOrNull(doctorDueDate),
  });

  Future<void> end({
    required String id,
    required PregnancyStatus status,
    required DateTime endedOn,
  }) {
    if (status == PregnancyStatus.active) {
      throw ArgumentError.value(
        status,
        'status',
        'completed veya ended olmalı',
      );
    }
    return _update(id, {
      'status': status.name,
      'ended_on': CalendarDate.format(endedOn),
    });
  }

  /// RLS yüzünden hiçbir satır güncellenmediyse sessizce başarı dönmez.
  Future<void> _update(String id, Map<String, dynamic> values) =>
      guardSupabase(() async {
        final rows = await _client.rest
            .from(_table)
            .update(values)
            .eq('id', id)
            .select('id');
        if (rows.isEmpty) throw const UnauthorizedFailure();
      });
}

final pregnancyRepositoryProvider = Provider<PregnancyRepository>(
  (ref) => PregnancyRepository(ref.watch(supabaseClientProvider)),
);
