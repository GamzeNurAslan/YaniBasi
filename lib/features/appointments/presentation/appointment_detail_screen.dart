import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/time/clock.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/empty_state.dart';
import '../domain/appointment.dart';
import '../domain/appointment_question.dart';
import 'appointment_actions_controller.dart';
import 'appointment_detail_view.dart';
import 'appointment_questions_controller.dart';
import 'appointment_questions_view.dart';
import 'appointments_providers.dart';
import '../../pregnancy/presentation/pregnancy_calendar_screen.dart';
import '../../pregnancy/presentation/pregnancy_summary_provider.dart';

/// `/randevular/:id`: randevu ayrıntısı ve soruları.
class AppointmentDetailScreen extends ConsumerStatefulWidget {
  const AppointmentDetailScreen({
    super.key,
    required this.id,
    this.onEdit,
    this.onDeleted,
  });

  final String id;
  final VoidCallback? onEdit;

  /// Silme başarılı olunca çağrılır (router listeye döner).
  final VoidCallback? onDeleted;

  @override
  ConsumerState<AppointmentDetailScreen> createState() =>
      _AppointmentDetailScreenState();
}

class _AppointmentDetailScreenState
    extends ConsumerState<AppointmentDetailScreen> {
  void _showError(Object error) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(userMessageOf(error))));
  }

  /// Soru işlemi: hata `SnackBar` olur, ekran açık kalır.
  Future<void> _question(
    Future<void> Function(AppointmentQuestionsController c) action,
  ) async {
    try {
      await action(
        ref.read(appointmentQuestionsControllerProvider(widget.id).notifier),
      );
    } on Object catch (e) {
      _showError(e);
    }
  }

  /// Randevu işlemi; başarılıysa `true`.
  Future<bool> _action(
    Future<void> Function(AppointmentActionsController c) action,
  ) async {
    await action(ref.read(appointmentActionsControllerProvider.notifier));
    final state = ref.read(appointmentActionsControllerProvider);
    if (state.hasError) {
      _showError(state.error!);
      return false;
    }
    return true;
  }

  Widget _questions(Appointment appointment) {
    final provider = appointmentQuestionsControllerProvider(widget.id);
    return AsyncValueView<List<AppointmentQuestion>>(
      value: ref.watch(provider),
      onRetry: () => ref.invalidate(provider),
      data: (items) => AppointmentQuestionsView(
        questions: items,
        readOnly: appointment.status == AppointmentStatus.cancelled,
        onAdd: (text) => _question((c) => c.add(text)),
        onEditText: (id, text) => _question((c) => c.editText(id, text)),
        onToggleAsked: (id, isAsked) =>
            _question((c) => c.setAsked(id, isAsked)),
        onReorder: (ids) => _question((c) => c.reorder(ids)),
        onDelete: (id) => _question((c) => c.delete(id)),
        emphasizeAnswerNote: appointment.status == AppointmentStatus.completed,
        onEditAnswerNote: (id, note) =>
            _question((c) => c.editAnswerNote(id, note)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final id = widget.id;
    // Soru görünümü `Expanded` kullanır: kaydırılan sayfada sınırlı yükseklik.
    final questionsHeight = math.max(
      360.0,
      MediaQuery.sizeOf(context).height * 0.7,
    );
    Future<void> changeStatus(AppointmentStatus status) async {
      await _action((c) => c.setStatus(id: id, status: status));
    }

    final loaded = ref.watch(appointmentProvider(id)).value;
    final questions = ref
        .watch(appointmentQuestionsControllerProvider(id))
        .value;
    final start = ref.watch(pregnancySummaryProvider).value?.pregnancyStart;
    return Scaffold(
      // Başlık sayfada (PNG 18); AppBar'da düzenle ve "⋮" menüsü.
      appBar: AppBar(
        actions: [
          if (loaded != null)
            AppointmentDetailActions(
              appointment: loaded,
              onEdit: () => widget.onEdit?.call(),
              onChangeStatus: changeStatus,
              onDelete: () async {
                if (await _action((c) => c.delete(id)) && mounted) {
                  widget.onDeleted?.call();
                }
              },
            ),
          const SizedBox(width: 4),
        ],
      ),
      body: AsyncValueView<Appointment?>(
        value: ref.watch(appointmentProvider(id)),
        onRetry: () => ref.invalidate(appointmentProvider(id)),
        isEmpty: (a) => a == null,
        empty: const EmptyState(message: 'Bu randevu bulunamadı.'),
        data: (a) => AppointmentDetailView(
          appointment: a!,
          today: ref.watch(clockProvider).today(),
          week: start == null
              ? null
              : PregnancyCalendarScreen.weekOf(a.scheduledAt, start),
          askedCount: questions?.where((q) => q.isAsked).length,
          questionCount: questions?.length,
          questionsSection: SizedBox(
            height: questionsHeight,
            child: _questions(a),
          ),
          onEdit: () => widget.onEdit?.call(),
          onChangeStatus: changeStatus,
        ),
      ),
    );
  }
}
