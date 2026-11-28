import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../domain/checklist.dart';

class ChecklistRepository {
  ChecklistRepository(this._client, this._bundle);

  final SupabaseClient _client;
  final AssetBundle _bundle;

  static const _table = 'checklist_progress';
  static const _listKey = 'hospital_bag';
  static const _templatePath = 'assets/checklists/hospital_bag_tr.json';

  Future<ChecklistTemplate> loadTemplate() async {
    final raw = await _bundle.loadString(_templatePath);
    return ChecklistTemplate.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<Set<String>> fetchCompletedKeys(String pregnancyId) =>
      guardSupabase(() async {
        final rows = await _client.rest
            .from(_table)
            .select('item_key')
            .eq('pregnancy_id', pregnancyId)
            .eq('list_key', _listKey)
            .order('item_key')
            .limit(200); // şablon 25–35 madde; güvenlik sınırı
        return {for (final row in rows) row['item_key'] as String};
      });

  /// `user_id` gönderilmez: DB varsayılanı `auth.uid()` doldurur.
  Future<void> mark({
    required String pregnancyId,
    required String itemKey,
  }) async {
    try {
      await guardSupabase(() async {
        await _client.rest.from(_table).insert({
          'pregnancy_id': pregnancyId,
          'list_key': _listKey,
          'item_key': itemKey,
        });
      });
    } on ConflictFailure {
      // Aynı madde zaten işaretli: istenen durum sağlanmış.
    }
  }

  /// Tekrarlanabilir: satır yoksa madde zaten işaretsizdir (ATDD BT4.3 satır 7).
  Future<void> unmark({required String pregnancyId, required String itemKey}) =>
      guardSupabase(() async {
        await _client.rest
            .from(_table)
            .delete()
            .eq('pregnancy_id', pregnancyId)
            .eq('list_key', _listKey)
            .eq('item_key', itemKey);
      });
}

final checklistRepositoryProvider = Provider<ChecklistRepository>(
  (ref) => ChecklistRepository(ref.watch(supabaseClientProvider), rootBundle),
);
