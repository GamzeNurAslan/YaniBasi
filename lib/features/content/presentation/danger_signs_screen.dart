import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/icon_badge.dart';
import '../domain/disclaimers.dart';
import 'emergency_call_button.dart';

/// Gebelikte tehlike işaretleri. Statik metin; veri çekmez.
class DangerSignsScreen extends StatelessWidget {
  const DangerSignsScreen({super.key, this.onOpenSource, this.onCall});

  /// Testlerde bağlantı açmayı değiştirmek için; boşsa tarayıcı açılır.
  final void Function(Uri uri)? onOpenSource;

  /// Testlerde 112 aramasını değiştirmek için (M7.5).
  final EmergencyCallLauncher? onCall;

  static const sourceTitle =
      'Doğum Öncesi Bakım Yönetim Rehberi (2018), madde 6.2';
  static const sourcePublisher = 'T.C. Sağlık Bakanlığı';
  static final sourceUri = Uri.parse(
    'https://platform.who.int/docs/default-source/mca-documents/'
    'policy-documents/guideline/'
    'TUR-MN-21-01-GUIDELINE-2018-tur-Antenatal-Care-Management-Guidelines.pdf',
  );

  Future<void> _open(BuildContext context) async {
    final custom = onOpenSource;
    if (custom != null) {
      custom(sourceUri);
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    var opened = false;
    try {
      opened = await launchUrl(sourceUri, mode: LaunchMode.externalApplication);
    } on Object {
      opened = false;
    }
    if (!opened) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Bağlantı açılamadı.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text(Disclaimers.dangerSignsTitle)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppCard(
                color: AppColors.peach,
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const IconBadge(icon: Icons.call_outlined),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Text(
                            Disclaimers.emergencyCall,
                            style: theme.textTheme.titleMedium,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    EmergencyCallButton(onCall: onCall),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Gebelikte tehlike işaretleri',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              AppCard(
                color: AppColors.butter,
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final sign in Disclaimers.dangerSigns)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text('• $sign'),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Text('Kaynak', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              AppCard(
                onTap: () => _open(context),
                child: Row(
                  children: [
                    const IconBadge(
                      icon: Icons.menu_book_outlined,
                      color: AppColors.mist,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(sourceTitle),
                          Text(
                            sourcePublisher,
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
              const SizedBox(height: 16),
              Text(Disclaimers.general, style: theme.textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}
