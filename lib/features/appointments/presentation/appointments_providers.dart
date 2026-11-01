import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/supabase/supabase_providers.dart';
import '../../../core/time/clock.dart';
import '../data/appointment_question_repository.dart';
import '../data/appointment_repository.dart';
import '../domain/appointment.dart';
import '../domain/appointment_question.dart';

/// Yaklaşan randevular, en yakın önce.
final upcomingAppointmentsProvider =
    FutureProvider.autoDispose<List<Appointment>>((ref) {
      ref.watch(currentUserIdProvider);
      final now = ref.watch(clockProvider).now();
      return ref.watch(appointmentRepositoryProvider).listUpcoming(now: now);
    });

/// Geçmiş randevular, en yeni önce.
final pastAppointmentsProvider = FutureProvider.autoDispose<List<Appointment>>((
  ref,
) {
  ref.watch(currentUserIdProvider);
  final now = ref.watch(clockProvider).now();
  return ref.watch(appointmentRepositoryProvider).listPast(now: now);
});

/// Tek randevu; yoksa veya başkasınınsa `null`.
final appointmentProvider = FutureProvider.autoDispose
    .family<Appointment?, String>((ref, id) {
      ref.watch(currentUserIdProvider);
      return ref.watch(appointmentRepositoryProvider).fetch(id);
    });

/// Bir randevunun soruları, `position` artan.
final appointmentQuestionsProvider = FutureProvider.autoDispose
    .family<List<AppointmentQuestion>, String>((ref, appointmentId) {
      ref.watch(currentUserIdProvider);
      return ref
          .watch(appointmentQuestionRepositoryProvider)
          .list(appointmentId);
    });

/// Ana sayfa kartı (G4.2): ilk yaklaşan `planned` randevu; yoksa `null`.
final nextAppointmentProvider = FutureProvider.autoDispose<Appointment?>((
  ref,
) async {
  final upcoming = await ref.watch(upcomingAppointmentsProvider.future);
  for (final a in upcoming) {
    if (a.status == AppointmentStatus.planned) return a;
  }
  return null;
});
