import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/empty_state.dart';
import '../domain/disclaimers.dart';
import '../domain/weekly_content.dart';

/// Bir haftanın kaynaklı içeriği. Yalnızca `published` içerik gösterilir.
class WeekDetailView extends StatelessWidget {
  const WeekDetailView({
    super.key,
    required this.week,
    required this.content,
    required this.sources,
    required this.onOpenSource,
  });

  final int week;
  final WeekContent? content;
  final List<ContentSource> sources;
  final void Function(Uri uri) onOpenSource;

  static const preparingMessage = 'Bu hafta için içerik hazırlanıyor.';

  @override
  Widget build(BuildContext context) {
    final item = content;
    if (item == null || item.status != ContentStatus.published) {
      return const EmptyState(message: preparingMessage);
    }
    final theme = Theme.of(context);
    final reviewedOn = item.reviewedOn;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('$week. hafta', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(item.title, style: theme.textTheme.headlineSmall),
            const SizedBox(height: 24),
            _Section(title: 'Bebeğin', body: item.baby),
            const SizedBox(height: 24),
            _Section(title: 'Sen', body: item.mother),
            if (item.tips.isNotEmpty) ...[
              const SizedBox(height: 24),
              Text('Öneriler', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              for (final tip in item.tips)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text('• $tip'),
                ),
            ],
            if (sources.isNotEmpty) ...[
              const SizedBox(height: 24),
              Text('Kaynaklar', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              for (final source in sources)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: AppCard(
                    onTap: () => onOpenSource(Uri.parse(source.url)),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(source.title),
                              Text(
                                source.publisher,
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.open_in_new_outlined),
                      ],
                    ),
                  ),
                ),
            ],
            if (reviewedOn != null) ...[
              const SizedBox(height: 16),
              Text(
                'Son gözden geçirme: '
                '${DateFormat('d MMMM y', 'tr_TR').format(reviewedOn)}',
                style: theme.textTheme.bodySmall,
              ),
            ],
            const SizedBox(height: 16),
            Text(Disclaimers.contentReview, style: theme.textTheme.bodySmall),
            const SizedBox(height: 8),
            Text(Disclaimers.general, style: theme.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        Text(body),
      ],
    );
  }
}
