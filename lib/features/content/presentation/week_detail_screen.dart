import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/error_state.dart';
import '../../pregnancy/presentation/pregnancy_summary_provider.dart';
import '../data/weekly_content_source.dart';
import '../domain/weekly_content.dart';
import 'week_detail_view.dart';

typedef UrlOpener = Future<bool> Function(Uri uri);

Future<bool> _launchExternal(Uri uri) {
  return launchUrl(uri, mode: LaunchMode.externalApplication);
}

class WeekDetailScreen extends ConsumerWidget {
  const WeekDetailScreen({super.key, required this.week, this.openUrl});

  final int week;

  /// Testlerde bağlantı açmayı değiştirmek için; boşsa tarayıcı açılır.
  final UrlOpener? openUrl;

  Future<void> _open(BuildContext context, Uri uri) async {
    final messenger = ScaffoldMessenger.of(context);
    var opened = false;
    // Yalnızca https bağlantılar açılır.
    if (uri.scheme == 'https') {
      try {
        opened = await (openUrl ?? _launchExternal)(uri);
      } on Object {
        opened = false;
      }
    }
    if (!opened) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Bağlantı açılamadı.')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(weeklyContentProvider);
    // İçerik yerel dosyadan gelir: ağ mesajı yerine belgedeki metin
    // (ekran-akislari §3.2).
    if (value.hasError && !value.hasValue) {
      return ErrorState(
        message: 'İçerik yüklenemedi. Tekrar dene.',
        onRetry: () => ref.invalidate(weeklyContentProvider),
      );
    }
    return AsyncValueView<WeeklyContentFile>(
      value: value,
      onRetry: () => ref.invalidate(weeklyContentProvider),
      data: (file) {
        final content = file.publishedWeek(week);
        return WeekDetailView(
          week: week,
          content: content,
          sources: [
            for (final id in content?.sourceIds ?? const <String>[])
              ?file.sourceById(id),
          ],
          onOpenSource: (uri) => _open(context, uri),
          // Hafta çipleri ve önceki/sonraki düğmeleri (4–40). Kullanıcının
          // haftası kil noktayla (devir-ve-kararlar §3.3-4, onaylandı).
          onSelectWeek: (n) => context.go('/ana-sayfa/hafta/$n'),
          currentWeek: ref.watch(pregnancySummaryProvider).value?.weeks,
        );
      },
    );
  }
}
