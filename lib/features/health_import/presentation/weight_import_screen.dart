import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_failure.dart';
import '../data/health_connect_data_source.dart';
import 'weight_import_controller.dart';
import 'weight_import_view.dart';

/// `/takip/kilo-aktar` (prototip).
class WeightImportScreen extends ConsumerWidget {
  const WeightImportScreen({super.key, this.onClose});

  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(weightImportControllerProvider);
    final controller = ref.read(weightImportControllerProvider.notifier);
    final error = state.error;
    return Scaffold(
      appBar: AppBar(title: const Text('Kilo aktar')),
      body: WeightImportView(
        status: state.status,
        candidates: state.candidates,
        importedCount: state.importedCount,
        isBusy: state.isBusy,
        isFakeSource: ref.watch(healthConnectDataSourceProvider).isFake,
        errorMessage: error == null ? null : userMessageOf(error),
        onScan: controller.scan,
        onImport: controller.import,
        onClose: () => onClose?.call(),
      ),
    );
  }
}
