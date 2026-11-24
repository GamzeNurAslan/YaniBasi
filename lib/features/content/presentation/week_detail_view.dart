import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/icon_badge.dart';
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
            AppCard(
              color: theme.colorScheme.secondaryContainer,
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$week. hafta',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontSize: 34,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(item.title, style: theme.textTheme.titleMedium),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _Section(
              title: 'Bebeğin',
              body: item.baby,
              icon: Icons.child_care_outlined,
              color: theme.colorScheme.tertiaryContainer,
            ),
            const SizedBox(height: 16),
            _Section(
              title: 'Sen',
              body: item.mother,
              icon: Icons.favorite_border,
              color: theme.colorScheme.primaryContainer,
            ),
            if (item.tips.isNotEmpty) ...[
              const SizedBox(height: 16),
              AppCard(
                color: AppColors.butter,
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _SectionTitle(
                      title: 'Öneriler',
                      icon: Icons.lightbulb_outline,
                    ),
                    const SizedBox(height: 12),
                    for (final tip in item.tips)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Icon(
                                Icons.check_circle_outline,
                                size: 20,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(child: Text(tip)),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
            if (sources.isNotEmpty) ...[
              const SizedBox(height: 24),
              Text('Kaynaklar', style: theme.textTheme.titleLarge),
              const SizedBox(height: 12),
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

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, required this.icon});

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconBadge(icon: icon),
        const SizedBox(width: 12),
        Expanded(
          child: Text(title, style: Theme.of(context).textTheme.titleLarge),
        ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.body,
    required this.icon,
    required this.color,
  });

  final String title;
  final String body;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      color: color,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionTitle(title: title, icon: icon),
          const SizedBox(height: 12),
          Text(body),
        ],
      ),
    );
  }
}
