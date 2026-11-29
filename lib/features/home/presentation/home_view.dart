import 'package:flutter/material.dart';

import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/icon_badge.dart';

class HomeView extends StatelessWidget {
  const HomeView({
    super.key,
    this.displayName,
    this.pregnancySection,
    this.weeklyContentSection,
    this.appointmentSection,
    this.checklistSection,
    this.reportSection,
    this.toolsSection,
    this.onOpenDangerSigns,
    this.emergencyAction,
  });

  final String? displayName;
  final Widget? pregnancySection;
  final Widget? weeklyContentSection;
  final Widget? appointmentSection;
  final Widget? checklistSection;

  /// "Doktor için rapor" girişi (paket P).
  final Widget? reportSection;

  /// Araçlar girişi: kasılma zamanlayıcı, tekme sayacı, nefes.
  final Widget? toolsSection;
  final VoidCallback? onOpenDangerSigns;

  /// Tehlike kartının altındaki "112'yi ara" alanı (M7.5).
  final Widget? emergencyAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final name = displayName?.trim();
    final sections = [
      pregnancySection,
      weeklyContentSection,
      appointmentSection,
      checklistSection,
      reportSection,
      toolsSection,
    ].whereType<Widget>();
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              name == null || name.isEmpty ? 'Merhaba' : 'Merhaba, $name',
              style: theme.textTheme.headlineMedium,
            ),
            const SizedBox(height: 20),
            for (final section in sections) ...[
              section,
              const SizedBox(height: 16),
            ],
            AppCard(
              onTap: onOpenDangerSigns,
              child: Row(
                children: [
                  IconBadge(
                    icon: Icons.info_outline,
                    color: theme.colorScheme.secondaryContainer,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Ne zaman hemen yardım almalısın?',
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  const Icon(Icons.chevron_right),
                ],
              ),
            ),
            if (emergencyAction case final action?) ...[
              const SizedBox(height: 16),
              action,
            ],
          ],
        ),
      ),
    );
  }
}
