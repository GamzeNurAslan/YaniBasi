import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/widgets/error_state.dart';
import '../domain/report_data.dart';
import 'report_preview_view.dart';
import 'report_provider.dart';

/// `/ana-sayfa/rapor/onizleme`: seçeneklerle raporu önizlemek.
class ReportPreviewScreen extends ConsumerWidget {
  const ReportPreviewScreen({super.key, required this.options});

  final ReportOptions options;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = reportDataProvider(options);
    final value = ref.watch(provider);
    final data = value.value;
    if (data != null) {
      // PDF ve paylaşım GC5.2'de bağlanır; o zamana kadar "Paylaş" kapalı.
      return ReportPreviewView(data: data);
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Rapor önizleme')),
      body: value.hasError
          ? ErrorState(
              message: userMessageOf(value.error!),
              onRetry: () => ref.invalidate(provider),
            )
          : const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Rapor hazırlanıyor.'),
                ],
              ),
            ),
    );
  }
}
