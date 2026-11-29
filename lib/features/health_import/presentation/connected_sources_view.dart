import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/disclaimer_text.dart';
import '../../../core/widgets/eyebrow.dart';
import '../../../core/widgets/icon_badge.dart';
import '../../../core/widgets/info_banner.dart';
import '../../measurements/domain/measurement_type.dart';

/// "Bağlı kaynaklar" (YT12, PNG 40). Saf görünüm: durum ve izinler
/// parametreyle gelir. Cihaz taraması yok; saat/tartı yalnızca açıklama.
class ConnectedSourcesView extends StatelessWidget {
  const ConnectedSourcesView({
    super.key,
    required this.available,
    required this.granted,
    required this.lastRead,
    required this.now,
    required this.onReadNow,
    required this.onPermissions,
    this.isFakeSource = false,
    this.alertEnabled,
    this.onOpenAlert,
  });

  final bool available;
  final Set<MeasurementType> granted;
  final DateTime? lastRead;
  final DateTime now;
  final VoidCallback onReadNow;
  final VoidCallback onPermissions;
  final bool isFakeSource;

  /// "Yakınına haber ver" (YT-S): `null` iken satır yok.
  final bool? alertEnabled;
  final VoidCallback? onOpenAlert;

  static const writersNote =
      'Yanıbaşı saatine doğrudan bağlanmaz. Saatin verisini Health '
      "Connect'e yazmalı; Samsung Health, Fitbit ve Wear OS yazar, bazı "
      'markalar yazmaz.';
  static const privacyNote =
      "Yalnızca okuma izni istenir; Yanıbaşı Health Connect'e hiçbir şey "
      'yazmaz. İzni Telefon Ayarları → Health Connect\'ten geri alabilirsin.';
  static const unavailableNote = 'Bu telefonda Health Connect yok.';

  /// "Bugün, 09:20" / "Dün, 18:05" / "28.11.2026, 08:00"; yoksa "Henüz yok".
  static String lastReadLabel(DateTime? at, DateTime now) {
    if (at == null) return 'Henüz yok';
    String two(int v) => v.toString().padLeft(2, '0');
    final time = '${two(at.hour)}:${two(at.minute)}';
    final day = DateTime(at.year, at.month, at.day);
    final today = DateTime(now.year, now.month, now.day);
    final diff = DateTime.utc(
      today.year,
      today.month,
      today.day,
    ).difference(DateTime.utc(day.year, day.month, day.day)).inDays;
    if (diff == 0) return 'Bugün, $time';
    if (diff == 1) return 'Dün, $time';
    return '${two(at.day)}.${two(at.month)}.${at.year}, $time';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final connected = available && granted.isNotEmpty;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const IconBadge(
                    icon: Icons.favorite_outline,
                    tone: IconBadgeTone.sky,
                    large: true,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Health Connect', style: theme.titleLarge),
                        Text(
                          'Telefondaki sağlık verisi merkezi',
                          style: theme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  _StatusPill(
                    label: !available
                        ? 'Yok'
                        : connected
                        ? 'Bağlı'
                        : 'İzin yok',
                    ok: connected,
                  ),
                ],
              ),
              if (isFakeSource) ...[
                const SizedBox(height: 12),
                const InfoBanner(
                  text: 'Prototip: uydurma kaynak kullanılıyor.',
                  tone: InfoBannerTone.warning,
                ),
              ],
              const SizedBox(height: 16),
              const Divider(height: 1),
              const SizedBox(height: 12),
              if (!available)
                Text(unavailableNote, style: theme.bodyMedium)
              else ...[
                Text('Okuma izinleri', style: theme.labelLarge),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final t in const [
                      MeasurementType.weight,
                      MeasurementType.bloodPressure,
                      MeasurementType.bloodGlucose,
                      MeasurementType.pulse,
                    ])
                      _PermissionChip(type: t, granted: granted.contains(t)),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: Text('Son okuma', style: theme.bodyMedium)),
                    Text(lastReadLabel(lastRead, now), style: theme.titleSmall),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        label: 'Şimdi oku',
                        onPressed: onReadNow,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AppButton(
                        label: 'İzinler',
                        variant: AppButtonVariant.secondary,
                        onPressed: onPermissions,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 24),
        const Eyebrow("Veriyi Health Connect'e yazanlar"),
        const SizedBox(height: 12),
        const AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              _WriterRow(
                icon: Icons.watch_outlined,
                title: 'Akıllı saat',
                subtitle: 'Samsung Health üzerinden · nabız',
              ),
              Divider(height: 1),
              _WriterRow(
                icon: Icons.monitor_weight_outlined,
                title: 'Akıllı tartı',
                subtitle: 'Kilo',
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const InfoBanner(text: writersNote),
        if (onOpenAlert case final open?) ...[
          const SizedBox(height: 16),
          AppCard(
            onTap: open,
            child: Row(
              children: [
                const IconBadge(
                  icon: Icons.notifications_none_outlined,
                  tone: IconBadgeTone.dark,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Yakınına haber ver', style: theme.titleMedium),
                      Text(
                        '${(alertEnabled ?? false) ? 'Açık' : 'Kapalı'} · '
                        'nabız sınırını sen belirlersin',
                        style: theme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: AppColors.muted),
              ],
            ),
          ),
        ],
        const SizedBox(height: 16),
        const DisclaimerText(privacyNote, icon: Icons.shield_outlined),
      ],
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.label, required this.ok});

  final String label;
  final bool ok;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: ok ? AppColors.seafoam : AppColors.paper,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            ok ? Icons.check : Icons.close,
            size: 15,
            color: ok ? AppColors.primaryDark : AppColors.muted,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: ok ? AppColors.primaryDark : AppColors.muted,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// İzin çipi: verilen çam açığı + tik, verilmeyen beyaz + çarpı + soluk metin.
class _PermissionChip extends StatelessWidget {
  const _PermissionChip({required this.type, required this.granted});

  final MeasurementType type;
  final bool granted;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: '${type.label}, ${granted ? 'izin var' : 'izin yok'}',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: granted ? AppColors.seafoam : AppColors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: granted ? AppColors.primary : AppColors.stone,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              granted ? Icons.check : Icons.close,
              size: 16,
              color: granted ? AppColors.primaryDark : AppColors.muted,
            ),
            const SizedBox(width: 6),
            Text(
              type.label,
              style: Theme.of(context).textTheme.titleSmall
                  ?.copyWith(color: granted ? AppColors.deep : AppColors.muted),
            ),
          ],
        ),
      ),
    );
  }
}

class _WriterRow extends StatelessWidget {
  const _WriterRow({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          IconBadge(icon: icon, tone: IconBadgeTone.sand),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.titleMedium),
                Text(subtitle, style: theme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
