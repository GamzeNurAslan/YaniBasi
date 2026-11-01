import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/async_value_view.dart';
import '../domain/appointment.dart';
import 'appointment_list_view.dart';
import 'appointments_providers.dart';

/// `/randevular`: yaklaşan ve geçmiş randevular. Yönlendirmeyi router
/// callback'lerle yapar.
class AppointmentsScreen extends ConsumerWidget {
  const AppointmentsScreen({super.key, this.onAdd, this.onOpen});

  final VoidCallback? onAdd;
  final void Function(String id)? onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void retry() {
      ref.invalidate(upcomingAppointmentsProvider);
      ref.invalidate(pastAppointmentsProvider);
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Randevular')),
      body: AsyncValueView<List<Appointment>>(
        value: ref.watch(upcomingAppointmentsProvider),
        onRetry: retry,
        data: (upcoming) => AsyncValueView<List<Appointment>>(
          value: ref.watch(pastAppointmentsProvider),
          onRetry: retry,
          data: (past) => AppointmentListView(
            upcoming: upcoming,
            past: past,
            onOpen: (a) => onOpen?.call(a.id),
            onAdd: () => onAdd?.call(),
          ),
        ),
      ),
    );
  }
}
