import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/time/clock.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/empty_state.dart';
import '../../pregnancy/domain/pregnancy.dart';
import '../../pregnancy/presentation/active_pregnancy_controller.dart';
import '../data/reminder_scheduler.dart';
import '../domain/appointment.dart';
import 'appointment_actions_controller.dart';
import 'appointment_form_view.dart';
import 'appointments_providers.dart';

/// `/randevular/yeni` (`id == null`) ve `/randevular/:id/duzenle`.
class AppointmentFormScreen extends ConsumerStatefulWidget {
  const AppointmentFormScreen({super.key, this.id, this.onSaved});

  final String? id;

  /// Kayıt başarılı olunca randevunun `id`'siyle çağrılır (router detaya gider).
  final void Function(String id)? onSaved;

  @override
  ConsumerState<AppointmentFormScreen> createState() =>
      _AppointmentFormScreenState();
}

class _AppointmentFormScreenState extends ConsumerState<AppointmentFormScreen> {
  // Denetleyici detayla ortak; başka ekrandaki eski hata burada gösterilmez.
  bool _attempted = false;

  Future<void> _save(AppointmentInput input) async {
    setState(() => _attempted = true);
    final id = await ref
        .read(appointmentActionsControllerProvider.notifier)
        .save(id: widget.id, input: input);
    if (!mounted || id == null) return;
    await _warnIfNotificationsOff(input);
    if (!mounted) return;
    widget.onSaved?.call(id);
  }

  /// Hatırlatma seçili ama bildirim izni kapalıysa bilgi verir; kaydı etkilemez.
  Future<void> _warnIfNotificationsOff(AppointmentInput input) async {
    if (input.reminderOffsetMinutes == null) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      final enabled = await ref
          .read(reminderSchedulerProvider)
          .areNotificationsEnabled();
      if (!enabled) {
        messenger.showSnackBar(
          const SnackBar(
            content: Text('Bildirim izni kapalı, hatırlatma gönderilemez.'),
          ),
        );
      }
    } catch (_) {}
  }

  Widget _form({required String pregnancyId, AppointmentInput? initial}) {
    final state = ref.watch(appointmentActionsControllerProvider);
    return AppointmentFormView(
      now: ref.watch(clockProvider).now(),
      pregnancyId: pregnancyId,
      initial: initial,
      isSubmitting: state.isLoading,
      errorMessage: _attempted && state.hasError
          ? userMessageOf(state.error!)
          : null,
      onSubmit: _save,
    );
  }

  @override
  Widget build(BuildContext context) {
    final id = widget.id;
    return Scaffold(
      appBar: AppBar(
        title: Text(id == null ? 'Randevu ekle' : 'Randevuyu düzenle'),
      ),
      body: id == null
          ? AsyncValueView<Pregnancy?>(
              value: ref.watch(activePregnancyProvider),
              onRetry: () => ref.invalidate(activePregnancyProvider),
              isEmpty: (p) => p == null,
              empty: const EmptyState(
                message: 'Randevu eklemek için önce gebelik bilgilerini ekle.',
              ),
              data: (p) => _form(pregnancyId: p!.id),
            )
          : AsyncValueView<Appointment?>(
              value: ref.watch(appointmentProvider(id)),
              onRetry: () => ref.invalidate(appointmentProvider(id)),
              isEmpty: (a) => a == null,
              empty: const EmptyState(message: 'Bu randevu bulunamadı.'),
              data: (a) =>
                  _form(pregnancyId: a!.pregnancyId, initial: _inputOf(a)),
            ),
    );
  }

  static AppointmentInput _inputOf(Appointment a) => AppointmentInput(
    pregnancyId: a.pregnancyId,
    title: a.title,
    scheduledAt: a.scheduledAt,
    doctorName: a.doctorName,
    location: a.location,
    notes: a.notes,
    status: a.status,
    reminderOffsetMinutes: a.reminderOffsetMinutes,
  );
}
