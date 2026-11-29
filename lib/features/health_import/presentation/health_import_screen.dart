import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/app_failure.dart';
import '../data/health_connect_data_source.dart';
import '../domain/health_connect_privacy.dart';
import 'health_import_controller.dart';
import 'health_import_view.dart';

/// `/takip/aktar` (BT7.H4): Health Connect'ten kilo, tansiyon, kan şekeri
/// ve nabız aktarımı.
class HealthImportScreen extends ConsumerWidget {
  const HealthImportScreen({super.key, this.onClose});

  static const title = 'Health Connect\'ten aktar';

  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(healthImportControllerProvider);
    final controller = ref.read(healthImportControllerProvider.notifier);
    final error = state.error;
    return Scaffold(
      appBar: AppBar(title: const Text(title)),
      body: SafeArea(
        child: HealthImportView(
          status: state.status,
          readings: state.readings,
          importedCount: state.importedCount,
          skippedCount: state.skippedCount,
          isBusy: state.isBusy,
          isFakeSource: ref.watch(healthConnectDataSourceProvider).isFake,
          errorMessage: error == null ? null : userMessageOf(error),
          onScan: controller.scan,
          onImport: (selected, contexts) =>
              controller.import(selected, glucoseContexts: contexts),
          onClose: () => onClose?.call(),
          onOpenPrivacy: () => context.push(HealthConnectPrivacy.route),
        ),
      ),
    );
  }
}
