import 'package:flutter/material.dart';

import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/info_banner.dart';
import '../domain/health_connect_privacy.dart';

/// Health Connect gizlilik metni. Statik; veri çekmez. Yeni tasarım (v1.3):
/// beyaz kartlar (`AppCardTone.plain`, `stone` kenarlık), öğrenci notu bal
/// tonlu `InfoBanner`.
class HealthConnectPrivacyView extends StatelessWidget {
  const HealthConnectPrivacyView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (heading, body) in HealthConnectPrivacy.sections) ...[
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(heading, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Text(body, style: theme.textTheme.bodyLarge),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
          const InfoBanner(
            text: HealthConnectPrivacy.studentNote,
            tone: InfoBannerTone.note,
          ),
        ],
      ),
    );
  }
}
