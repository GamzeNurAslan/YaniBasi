import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/appointment_repository.dart';
import '../data/reminder_scheduler.dart';
import '../domain/appointment.dart';
import 'appointments_providers.dart';

/// Randevu ekleme, düzenleme, durum değiştirme ve silme. Durum yalnızca
/// işlemin sonucudur (yükleniyor / hata); veri sağlayıcılardadır.
class AppointmentActionsController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  /// `id` yoksa yeni kayıt, varsa güncelleme. Başarılıysa randevunun
  /// `id`'sini, hata olursa `null` döndürür (hata `state`'tedir).
  Future<String?> save({String? id, required AppointmentInput input}) async {
    final repo = ref.read(appointmentRepositoryProvider);
    String? savedId;
    await _run(() async {
      if (id != null) {
        await repo.update(id: id, input: input);
        savedId = id;
      } else {
        savedId = await repo.create(input);
      }
    });
    if (state.hasError) return null;

    if (input.reminderOffsetMinutes != null) {
      // İzin reddi veya eklenti hatası randevu kaydını bozmaz.
      try {
        await ref.read(reminderSchedulerProvider).requestPermission();
      } catch (_) {}
    }
    return savedId;
  }

  Future<void> setStatus({
    required String id,
    required AppointmentStatus status,
  }) {
    final repo = ref.read(appointmentRepositoryProvider);
    return _run(() => repo.setStatus(id: id, status: status));
  }

  Future<void> delete(String id) {
    final repo = ref.read(appointmentRepositoryProvider);
    return _run(() => repo.delete(id));
  }

  Future<void> _run(Future<void> Function() body) async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard(body);
    if (!ref.mounted) return;
    state = result;
    if (!result.hasError) {
      // nextAppointmentProvider yaklaşanları izlediği için o da yenilenir.
      ref.invalidate(upcomingAppointmentsProvider);
      ref.invalidate(pastAppointmentsProvider);
      ref.invalidate(appointmentProvider);
    }
  }
}

final appointmentActionsControllerProvider =
    AsyncNotifierProvider<AppointmentActionsController, void>(
      AppointmentActionsController.new,
    );
