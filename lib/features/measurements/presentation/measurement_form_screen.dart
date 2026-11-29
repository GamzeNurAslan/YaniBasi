import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/time/clock.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/empty_state.dart';
import '../domain/measurement.dart';
import '../domain/measurement_input.dart';
import '../domain/measurement_type.dart';
import 'measurement_form_controller.dart';
import 'measurement_form_view.dart';
import 'measurements_controller.dart';

/// `/takip/yeni` (`id == null`) ve `/takip/:id`.
class MeasurementFormScreen extends ConsumerStatefulWidget {
  const MeasurementFormScreen({
    super.key,
    this.id,
    this.onSaved,
    this.initialType,
  });

  /// `?tur=` ile gelen tür (yeni kayıtta ön seçim).
  final MeasurementType? initialType;

  /// Bilinmeyen ya da boş `tur` değeri `null` olur (varsayılan: kilo).
  static MeasurementType? typeFromQuery(String? value) {
    for (final t in MeasurementType.values) {
      if (t.dbValue == value) return t;
    }
    return null;
  }

  final String? id;

  /// Kayıt başarılı olunca çağrılır (router listeye döner).
  final VoidCallback? onSaved;

  @override
  ConsumerState<MeasurementFormScreen> createState() =>
      _MeasurementFormScreenState();
}

class _MeasurementFormScreenState extends ConsumerState<MeasurementFormScreen> {
  // Denetleyici listeyle ortak; başka ekrandaki eski hata burada gösterilmez.
  bool _attempted = false;

  Future<void> _save(MeasurementInput input) async {
    setState(() => _attempted = true);
    await ref
        .read(measurementFormControllerProvider.notifier)
        .save(id: widget.id, input: input);
    if (!mounted || ref.read(measurementFormControllerProvider).hasError) {
      return;
    }
    widget.onSaved?.call();
  }

  Widget _form({MeasurementInput? initial}) {
    final state = ref.watch(measurementFormControllerProvider);
    return MeasurementFormView(
      now: ref.watch(clockProvider).now(),
      initial: initial,
      initialType: widget.initialType,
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
      appBar: AppBar(title: Text(id == null ? 'Ölçüm ekle' : 'Ölçümü düzenle')),
      body: id == null
          ? _form()
          : AsyncValueView<Measurement?>(
              value: ref.watch(measurementProvider(id)),
              onRetry: () => ref.invalidate(measurementProvider(id)),
              isEmpty: (m) => m == null,
              empty: const EmptyState(message: 'Bu ölçüm bulunamadı.'),
              data: (m) => _form(initial: _inputOf(m!)),
            ),
    );
  }

  static MeasurementInput _inputOf(Measurement m) => MeasurementInput(
    type: m.type,
    measuredAt: m.measuredAt,
    weightKg: m.weightKg,
    systolicMmhg: m.systolicMmhg,
    diastolicMmhg: m.diastolicMmhg,
    pulseBpm: m.pulseBpm,
    glucoseMgDl: m.glucoseMgDl,
    glucoseContext: m.glucoseContext,
    note: m.note,
  );
}
