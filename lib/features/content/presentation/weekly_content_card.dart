import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/eyebrow.dart';
import '../domain/weekly_content.dart';

/// Ana sayfadaki "Bu hafta okuyabileceğin" kartı. Yalnızca yayımlanmış içerik
/// gösterilir; taslak veya olmayan içerikte "hazırlanıyor" metni görünür.
class WeeklyContentCard extends StatelessWidget {
  const WeeklyContentCard({
    super.key,
    required this.week,
    required this.onOpen,
    this.content,
  });

  final int week;
  final WeekContent? content;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final published = content?.status == ContentStatus.published
        ? content
        : null;

    return AppCard(
      onTap: onOpen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Eyebrow('Bu hafta okuyabileceğin'),
          const SizedBox(height: 8),
          if (published == null)
            Text(
              '$week. hafta için içerik hazırlanıyor.',
              style: theme.textTheme.bodyLarge,
            )
          else ...[
            Text(published.title, style: theme.textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(
              published.baby.trim(),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyLarge,
            ),
            const SizedBox(height: 8),
            TextButton(
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                alignment: Alignment.centerLeft,
                foregroundColor: AppColors.deep,
              ),
              onPressed: onOpen,
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Devamını oku'),
                  SizedBox(width: 6),
                  Icon(Icons.arrow_forward, size: 18),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
