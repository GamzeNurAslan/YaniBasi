import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/time/clock.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../pregnancy/presentation/pregnancy_summary_provider.dart';
import '../domain/measurement.dart';
import '../domain/measurement_series.dart';
import '../domain/measurement_type.dart';
import 'measurement_filter.dart';
import 'measurement_form_controller.dart';
import 'measurement_list_view.dart';
import 'measurements_controller.dart';
import 'tracking_header.dart';
import 'weight_chart.dart';

/// `/takip`: ölçüm listesi. Yönlendirmeyi router callback'lerle yapar.
class MeasurementListScreen extends ConsumerStatefulWidget {
  const MeasurementListScreen({
    super.key,
    this.onAdd,
    this.onAddType,
    this.onEdit,
    this.onOpenSymptoms,
    this.onImportWeight,
    this.onOpenReport,
  });

  final VoidCallback? onAdd;

  /// "Ölçüm ekle": listede seçili tür (yoksa `null`) forma taşınır (YT7, `?tur=`).
  /// Verilirse [onAdd] yerine çağrılır.
  final void Function(MeasurementType? type)? onAddType;
  final void Function(Measurement)? onEdit;

  /// "Belirti günlüğü" girişi (`/takip/belirti`).
  final VoidCallback? onOpenSymptoms;

  /// Health Connect aktarımı (`/takip/aktar`, BT7.H4); `null` iken giriş yok.
  final VoidCallback? onImportWeight;

  /// Başlıktaki rapor kısayolu (YT7, PNG 13); `null` iken görünmez.
  final VoidCallback? onOpenReport;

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
    final weeks = ref.watch(pregnancySummaryProvider).value?.weeks;
    final header = TrackingHeader(
      tab: TrackingTab.measurements,
      onTab: (_) => widget.onOpenSymptoms?.call(),
      weekLabel: weeks == null ? null : '$weeks. hafta',
      onOpenReport: widget.onOpenReport,
      onImport: widget.onImportWeight,
    );

    // Sekme kökü: AppBar yok (plan §5.2-11). Veri yokken (yükleniyor, hata;
    // PNG 27) başlık ve bölümlü kontrol yerinde kalır.
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            if (!items.hasValue)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: header,
              ),
            Expanded(
              child: AsyncValueView<List<Measurement>>(
                value: items,
                onRetry: () => ref.invalidate(measurementsProvider(_filter)),
                data: (list) {
                  final chart =
                      _filter.type == null ||
                          _filter.type == MeasurementType.weight
                      ? WeightChart(points: weightSeries(list))
                      : null;

                  return MeasurementListView(
                    items: list,
                    selectedType: _filter.type,
                    selectedRange: _filter.range,
                    onTypeChanged: _setType,
                    onRangeChanged: _setRange,
                    onAdd: () => widget.onAddType != null
                        ? widget.onAddType!(_filter.type)
                        : widget.onAdd?.call(),
                    onEdit: (measurement) => widget.onEdit?.call(measurement),
                    onDelete: _delete,
                    chart: chart,
                    header: header,
                    now: ref.watch(clockProvider).now(),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
