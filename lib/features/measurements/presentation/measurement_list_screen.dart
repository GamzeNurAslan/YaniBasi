import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/widgets/async_value_view.dart';
import '../domain/measurement.dart';
import '../domain/measurement_series.dart';
import '../domain/measurement_type.dart';
import 'measurement_filter.dart';
import 'measurement_form_controller.dart';
import 'measurement_list_view.dart';
import 'measurements_controller.dart';
import 'weight_chart.dart';

/// `/takip`: ölçüm listesi. Yönlendirmeyi router callback'lerle yapar.
class MeasurementListScreen extends ConsumerStatefulWidget {
  const MeasurementListScreen({
    super.key,
    this.onAdd,
    this.onEdit,
    this.onOpenSymptoms,
    this.onImportWeight,
  });

  final VoidCallback? onAdd;
  final void Function(Measurement)? onEdit;

  /// "Belirti günlüğü" girişi (`/takip/belirti`).
  final VoidCallback? onOpenSymptoms;

  /// Health Connect aktarımı (`/takip/aktar`, BT7.H4); `null` iken giriş yok.
  final VoidCallback? onImportWeight;

  @override
  ConsumerState<MeasurementListScreen> createState() =>
      _MeasurementListScreenState();
}

class _MeasurementListScreenState extends ConsumerState<MeasurementListScreen> {
  MeasurementFilter _filter = const MeasurementFilter();

  void _setType(MeasurementType? type) {
    setState(() {
      _filter = MeasurementFilter(type: type, range: _filter.range);
    });
  }

  void _setRange(MeasurementRange range) {
    setState(() {
      _filter = MeasurementFilter(type: _filter.type, range: range);
    });
  }

  Future<void> _delete(Measurement item) async {
    await ref.read(measurementFormControllerProvider.notifier).delete(item.id);

    if (!mounted) return;

    final state = ref.read(measurementFormControllerProvider);

    if (state.hasError) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(userMessageOf(state.error!))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = ref.watch(measurementsProvider(_filter));

    return Scaffold(
      appBar: AppBar(
        // Sağda "Belirti günlüğü" ile yan yana 360 dp / 1,3 ölçekte sığmıyor.
        leading: widget.onImportWeight == null
            ? null
            : IconButton(
                tooltip: 'Health Connect\'ten aktar',
                onPressed: widget.onImportWeight,
                icon: const Icon(Icons.download_outlined),
              ),
        title: const Text('Takip'),
        actions: [
          TextButton.icon(
            onPressed: widget.onOpenSymptoms,
            icon: const Icon(Icons.note_alt_outlined),
            label: const Text('Belirti günlüğü'),
          ),
        ],
      ),
      body: AsyncValueView<List<Measurement>>(
        value: items,
        onRetry: () => ref.invalidate(measurementsProvider(_filter)),
        data: (list) {
          final chart =
              _filter.type == null || _filter.type == MeasurementType.weight
              ? WeightChart(points: weightSeries(list))
              : null;

          return MeasurementListView(
            items: list,
            selectedType: _filter.type,
            selectedRange: _filter.range,
            onTypeChanged: _setType,
            onRangeChanged: _setRange,
            onAdd: () => widget.onAdd?.call(),
            onEdit: (measurement) => widget.onEdit?.call(measurement),
            onDelete: _delete,
            chart: chart,
          );
        },
      ),
    );
  }
}
