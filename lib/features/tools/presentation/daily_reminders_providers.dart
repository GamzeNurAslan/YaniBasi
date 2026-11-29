import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/local_store.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../../../core/time/clock.dart';
import '../data/daily_reminder_scheduler.dart';
import '../domain/daily_reminders.dart';
import 'tools_providers.dart';

/// Su ve vitamin hatırlatıcı ayarları (YT10). Kullanıcıya özel anahtarla
/// yalnızca bu telefonda; sağlık değeri değil, saat ayarıdır.
class DailyReminderSettingsController
    extends AsyncNotifier<DailyReminderSettings> {
  String get _key =>
      userKey(ref.watch(currentUserIdProvider), 'daily_reminders');

  @override
  FutureOr<DailyReminderSettings> build() async =>
      DailyReminderSettings.fromJsonString(
        await ref.read(localStoreProvider).read(_key),
      );

  /// Kaydeder ve bildirimleri yeniden kurar. Kurulum hatası (izin yok,
  /// eklenti) ayarı geri almaz; uygulama çalışmaya devam eder.
  Future<void> save(DailyReminderSettings value) async {
    await ref.read(localStoreProvider).write(_key, value.toJsonString());
    state = AsyncData(value);
    try {
      await ref.read(dailyReminderSchedulerProvider).apply(value);
    } catch (_) {
      // Hatırlatma kurulamadı; ayar saklandı.
    }
  }
}

final dailyReminderSettingsProvider =
    AsyncNotifierProvider<
      DailyReminderSettingsController,
      DailyReminderSettings
    >(DailyReminderSettingsController.new);

/// Vitamin "Bugün aldım" kaydı (yerel, günlük).
class VitaminLogController extends AsyncNotifier<VitaminLog> {
  String get _key => userKey(ref.watch(currentUserIdProvider), 'vitamin_log');

  @override
  FutureOr<VitaminLog> build() async =>
      VitaminLog.fromJsonString(await ref.read(localStoreProvider).read(_key));

  Future<void> toggleToday() async {
    final next = (state.value ?? const VitaminLog()).toggle(
      todayKey(ref.read(clockProvider)),
    );
    await ref.read(localStoreProvider).write(_key, next.toJsonString());
    state = AsyncData(next);
  }
}

final vitaminLogProvider =
    AsyncNotifierProvider<VitaminLogController, VitaminLog>(
      VitaminLogController.new,
    );

/// Oturum açılınca kayıtlı ayarlara göre günlük hatırlatmaları kurar.
/// Çıkışta `reminderSyncProvider` bütün bildirimleri iptal eder.
final dailyReminderSyncProvider = FutureProvider<void>((ref) async {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return;
  final settings = await ref.watch(dailyReminderSettingsProvider.future);
  try {
    await ref.read(dailyReminderSchedulerProvider).apply(settings);
  } catch (_) {
    // İzin yok veya eklenti hatası: uygulama çalışır.
  }
});
