import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../domain/profile.dart';

const _columns = 'id, display_name, health_data_consent_at, consent_version';

class ProfileRepository {
  ProfileRepository(this._client);
  final SupabaseClient _client;

  String _uid() {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) throw const UnauthorizedFailure();
    return uid;
  }

  Future<Profile?> fetchMine() => guardSupabase(() async {
    final row = await _client.rest
        .from('profiles')
        .select(_columns)
        .eq('id', _uid())
        .maybeSingle();
    return row == null ? null : Profile.fromJson(row);
  });

  Future<void> updateDisplayName(String name) =>
      _update({'display_name': name.trim()});

  Future<void> recordConsent({required String version, required DateTime at}) =>
      _update({
        'health_data_consent_at': at.toUtc().toIso8601String(),
        'consent_version': version,
      });

  Future<void> withdrawConsent() =>
      _update({'health_data_consent_at': null, 'consent_version': null});

  /// RLS yüzünden hiçbir satır güncellenmediyse sessizce başarı dönmez.
  Future<void> _update(Map<String, dynamic> values) => guardSupabase(() async {
    final rows = await _client.rest
        .from('profiles')
        .update(values)
        .eq('id', _uid())
        .select('id');
    if (rows.isEmpty) throw const UnauthorizedFailure();
  });
}

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => ProfileRepository(ref.watch(supabaseClientProvider)),
);
