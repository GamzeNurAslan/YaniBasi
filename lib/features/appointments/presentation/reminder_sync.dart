import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/supabase/supabase_providers.dart';
import '../../../core/time/clock.dart';
import '../data/reminder_scheduler.dart';
import 'appointments_providers.dart';

/// Yaklaşan randevular değişince yerel hatırlatmaları yeniden kurar; oturum
/// kapanınca hepsini iptal eder. Scheduler hataları uygulamayı çökertmez.
final reminderSyncProvider = FutureProvider<void>((ref) async {
  final userId = ref.watch(currentUserIdProvider);
  final scheduler = ref.watch(reminderSchedulerProvider);

  if (userId == null) {
    // Oturum yokken liste okunmaz: RLS 42501 verir.
    await _safely(scheduler.cancelAll);
    return;
  }

  final appointments = await ref.watch(upcomingAppointmentsProvider.future);
  final now = ref.read(clockProvider).now();
  await _safely(() async {
    await scheduler.init();
    await scheduler.rescheduleAll(appointments, now: now);
  });
});

Future<void> _safely(Future<void> Function() body) async {
  try {
    await body();
  } catch (_) {
    // İzin yok veya eklenti hatası: hatırlatma kurulamaz, uygulama çalışır.
  }
}
