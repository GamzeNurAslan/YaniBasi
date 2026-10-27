import 'package:flutter/material.dart';

import '../../../core/widgets/app_card.dart';
import '../domain/weekly_content.dart';

/// Ana sayfadaki haftalık içerik kartı. Yalnızca yayımlanmış içerik gösterilir;
/// taslak veya olmayan içerikte "hazırlanıyor" metni görünür.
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

  static const excerptLength = 120;

  /// [text]'in ilk [excerptLength] karakteri; kelime ortasında kesmez.
  static String excerpt(String text) {
    final trimmed = text.trim();
    if (trimmed.length <= excerptLength) return trimmed;
    var cut = trimmed.substring(0, excerptLength);
    final lastSpace = cut.lastIndexOf(' ');
    if (lastSpace > 0) cut = cut.substring(0, lastSpace);
    return '${cut.trimRight()}…';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final published = content?.status == ContentStatus.published
        ? content
        : null;

    return AppCard(
      onTap: onOpen,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: theme.colorScheme.tertiaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.menu_book_outlined,
              color: theme.colorScheme.onSurface,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (published == null)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      '$week. hafta için içerik hazırlanıyor.',
                      style: theme.textTheme.bodyLarge,
                    ),
                  )
                else ...[
                  Text(published.title, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(excerpt(published.baby)),
                  const SizedBox(height: 4),
                  TextButton(
                    onPressed: onOpen,
                    child: const Text('Devamını oku'),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
