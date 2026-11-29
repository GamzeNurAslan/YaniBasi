import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/icon_badge.dart';
import '../domain/disclaimers.dart';
import 'emergency_call_button.dart';

/// Gebelikte tehlike işaretleri. Statik metin; veri çekmez.
class DangerSignsScreen extends StatelessWidget {
  const DangerSignsScreen({
    super.key,
    this.onOpenSource,
    this.onCall,
    this.contactAction,
  });

  /// Testlerde bağlantı açmayı değiştirmek için; boşsa tarayıcı açılır.
  final void Function(Uri uri)? onOpenSource;

  /// Testlerde 112 aramasını değiştirmek için (M7.5).
  final EmergencyCallLauncher? onCall;

  /// 112'nin altında "Ad kişisini ara" alanı (yakın kişi kayıtlıysa); screen
  /// bağlar.
  final Widget? contactAction;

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
                tone: AppCardTone.dark,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: AppColors.white.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.call_outlined,
                            size: 20,
                            color: AppColors.white,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Text(
                            Disclaimers.emergencyCall,
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: AppColors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // YT.F1 (PNG 12): koyu kartta beyaz 112 düğmesi; çerçeve yok.
                    FilledButtonTheme(
                      data: FilledButtonThemeData(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.white,
                          foregroundColor: AppColors.deep,
                        ),
                      ),
                      child: EmergencyCallButton(onCall: onCall),
                    ),
                    if (contactAction case final action?) ...[
                      const SizedBox(height: 12),
                      // Yakın kişi: koyu kartta çerçeveli beyaz yazı (PNG 12).
                      OutlinedButtonTheme(
                        data: OutlinedButtonThemeData(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.white,
                            backgroundColor: Colors.transparent,
                            minimumSize: const Size.fromHeight(52),
                            side: BorderSide(
                              color: AppColors.white.withValues(alpha: 0.4),
                            ),
                          ),
                        ),
                        child: action,
                      ),
                    ],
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
                padding: EdgeInsets.zero,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final (i, sign)
                        in Disclaimers.dangerSigns.indexed) ...[
                      if (i > 0) const Divider(height: 1),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: 32,
                              child: Text(
                                (i + 1).toString().padLeft(2, '0'),
                                style: theme.textTheme.bodySmall?.copyWith(
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ),
                            Expanded(
                              child: Text(
                                sign,
                                style: theme.textTheme.titleSmall,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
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
                    const IconBadge(icon: Icons.menu_book_outlined),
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
