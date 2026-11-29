import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/time/clock.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../measurements/presentation/tracking_header.dart';
import '../../pregnancy/presentation/pregnancy_summary_provider.dart';
import '../domain/symptom_log.dart';
import 'symptom_list_view.dart';
import 'symptoms_controller.dart';

/// `/takip/belirti`: belirti günlüğü listesi ve silme. Takip sekmesinin ikinci
/// bölümü (PNG 15): başlık ve bölümlü kontrol ölçüm listesiyle aynı.
class SymptomsScreen extends ConsumerStatefulWidget {
  const SymptomsScreen({
    super.key,
    this.onAdd,
    this.onOpenMeasurements,
    this.onOpenReport,
  });

  final VoidCallback? onAdd;

  /// Bölümlü kontrolde "Ölçümler" (`/takip`).
  final VoidCallback? onOpenMeasurements;

  /// Başlıktaki rapor kısayolu; `null` iken görünmez.
  final VoidCallback? onOpenReport;

  @override
  ConsumerState<SymptomsScreen> createState() => _SymptomsScreenState();
}

class _SymptomsScreenState extends ConsumerState<SymptomsScreen> {
  Future<void> _delete(SymptomLog item) async {
    await ref.read(symptomActionsControllerProvider.notifier).delete(item.id);
    if (!mounted) return;
    final state = ref.read(symptomActionsControllerProvider);
    if (state.hasError) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(userMessageOf(state.error!))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final value = ref.watch(symptomsProvider);
    final weeks = ref.watch(pregnancySummaryProvider).value?.weeks;
    final header = TrackingHeader(
      tab: TrackingTab.symptoms,
      onTab: (_) => widget.onOpenMeasurements?.call(),
      weekLabel: weeks == null ? null : '$weeks. hafta',
      onOpenReport: widget.onOpenReport,
    );
    // Veri yokken (yükleniyor, hata; PNG 27) başlık yerinde kalır.
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            if (!value.hasValue)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: header,
              ),
            Expanded(
              child: AsyncValueView<List<SymptomLog>>(
                value: value,
                onRetry: () => ref.invalidate(symptomsProvider),
                // Boş durum ve uyarı metni görünümün kendisinde.
                data: (items) => SymptomListView(
                  items: items,
                  onAdd: () => widget.onAdd?.call(),
                  onDelete: _delete,
                  header: header,
                  now: ref.watch(clockProvider).now(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
