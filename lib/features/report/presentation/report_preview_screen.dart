import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/time/clock.dart';
import '../../../core/widgets/error_state.dart';
import '../data/report_share.dart';
import '../domain/report_data.dart';
import 'report_preview_view.dart';
import 'report_provider.dart';

/// `/ana-sayfa/rapor/onizleme`: seçeneklerle raporu önizlemek ve paylaşmak.
class ReportPreviewScreen extends ConsumerStatefulWidget {
  const ReportPreviewScreen({super.key, required this.options});

  final ReportOptions options;

  @override
  ConsumerState<ReportPreviewScreen> createState() =>
      _ReportPreviewScreenState();
}

class _ReportPreviewScreenState extends ConsumerState<ReportPreviewScreen> {
  bool _isGenerating = false;

  /// Yalnızca kullanıcı "Paylaş"a basınca çalışır. Hata metni genel tutulur.
  Future<void> _share(ReportData data) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Raporu paylaş'),
        content: const Text(
          'Rapor sağlık bilgilerini içerir. Yalnızca güvendiğin kişilerle '
          '(ör. doktorunla) paylaş. Paylaştığın uygulama dosyanın bir '
          'kopyasını saklayabilir.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Vazgeç'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Paylaş'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final sharer = ref.read(reportSharerProvider);
    final now = ref.read(clockProvider).now();
    setState(() => _isGenerating = true);
    try {
      await sharer(data, now: now);
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Rapor paylaşılamadı. Tekrar dene.')),
      );
    } finally {
      if (mounted) setState(() => _isGenerating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = reportDataProvider(widget.options);
    final value = ref.watch(provider);
    final data = value.value;
    if (data != null) {
      return ReportPreviewView(
        data: data,
        isGenerating: _isGenerating,
        onShare: () => _share(data),
      );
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
