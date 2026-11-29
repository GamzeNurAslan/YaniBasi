import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/eyebrow.dart';
import '../../../core/widgets/icon_badge.dart';
import '../../auth/domain/auth_validators.dart';
import '../../content/domain/disclaimers.dart';
import '../domain/mask_email.dart';

const _months = [
  'Ocak',
  'Şubat',
  'Mart',
  'Nisan',
  'Mayıs',
  'Haziran',
  'Temmuz',
  'Ağustos',
  'Eylül',
  'Ekim',
  'Kasım',
  'Aralık',
];

String _turkishDate(DateTime d) => '${d.day} ${_months[d.month - 1]} ${d.year}';

/// Profildeki gebelik özeti (peach kart). Hepsi screen'den gelir.
typedef ProfilePregnancySummary = ({
  int weeks,
  int days,
  int trimester,
  DateTime? lmp,
  DateTime edd,
});

/// Profil (PNG 20): kimlik satırı (baş harf, ad, maskeli e-posta), gebelik
/// özeti, gruplu listeler. Henüz olmayan satırlar (hatırlatıcılar, bağlı
/// kaynaklar) eklenmez; callback verilmeyen satır görünmez.
class ProfileView extends StatefulWidget {
  const ProfileView({
    super.key,
    this.displayName,
    this.email,
    required this.hasConsent,
    this.consentAt,
    this.consentVersion,
    required this.onSaveDisplayName,
    this.onEditPregnancy,
    this.onOpenReport,
    this.onOpenEmergencyContact,
    this.onOpenReminders,
    this.onOpenConnectedSources,
    this.emergencyContactName,
    this.onWithdrawConsent,
    this.pregnancy,
    required this.signOutButton,
  });

  final String? displayName;
  final String? email;
  final bool hasConsent;
  final DateTime? consentAt;
  final String? consentVersion;
  final Future<void> Function(String name) onSaveDisplayName;
  final VoidCallback? onEditPregnancy;
  final VoidCallback? onOpenReport;
  final VoidCallback? onOpenEmergencyContact;

  /// "Hatırlatıcılar" (YT10: su, vitamin, sessiz saatler).
  final VoidCallback? onOpenReminders;

  /// "Bağlı kaynaklar" (YT12: Health Connect).
  final VoidCallback? onOpenConnectedSources;
  final String? emergencyContactName;
  final VoidCallback? onWithdrawConsent;
  final ProfilePregnancySummary? pregnancy;
  final Widget signOutButton;

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.displayName ?? '');
  bool _editing = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    await widget.onSaveDisplayName(_name.text.trim());
    if (mounted) setState(() => _editing = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final name = widget.displayName;
    final initial = (name == null || name.trim().isEmpty)
        ? null
        : name.trim().characters.first.toUpperCase();
    final consent = widget.hasConsent
        ? [
            'Verildi',
            if (widget.consentAt case final at?) _turkishDate(at),
            if (widget.consentVersion case final v?) 'sürüm $v',
          ].join(' · ')
        : 'Açık rıza henüz verilmedi.';

    final pregnancyRows = [
      if (widget.onEditPregnancy case final open?)
        _Row(
          icon: Icons.calendar_today_outlined,
          tone: IconBadgeTone.peach,
          title: 'Gebelik bilgileri',
          subtitle: 'Tarihleri düzenle, takibi sonlandır',
          onTap: open,
        ),
      if (widget.onOpenReport case final open?)
        _Row(
          icon: Icons.description_outlined,
          tone: IconBadgeTone.sky,
          title: 'Doktor raporu',
          subtitle: 'PDF oluştur ve paylaş',
          onTap: open,
        ),
    ];

    final settingsRows = [
      if (widget.onOpenEmergencyContact case final open?)
        _Row(
          icon: Icons.phone_outlined,
          tone: IconBadgeTone.dark,
          title: 'Acil durum kişisi',
          subtitle: widget.emergencyContactName ?? 'Yakınını ekle',
          onTap: open,
        ),
      if (widget.onOpenReminders case final open?)
        _Row(
          icon: Icons.notifications_none_outlined,
          tone: IconBadgeTone.sky,
          title: 'Hatırlatıcılar',
          subtitle: 'Su, vitamin, sessiz saatler',
          onTap: open,
        ),
      if (widget.onOpenConnectedSources case final open?)
        _Row(
          icon: Icons.link,
          tone: IconBadgeTone.sand,
          title: 'Bağlı kaynaklar',
          subtitle: 'Health Connect, akıllı saat',
          onTap: open,
        ),
    ];

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Profil', style: theme.headlineMedium),
            const SizedBox(height: 20),
            Row(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: AppColors.peach,
                    shape: BoxShape.circle,
                  ),
                  child: initial == null
                      ? const Icon(Icons.person_outline, color: AppColors.deep)
                      : Text(
                          initial,
                          style: theme.headlineSmall?.copyWith(
                            fontFamily: 'Fraunces',
                          ),
                        ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name ?? 'Adını ekle', style: theme.titleLarge),
                      if (widget.email case final email?)
                        Text(maskEmail(email), style: theme.bodySmall),
                    ],
                  ),
                ),
                if (!_editing)
                  IconButton.outlined(
                    tooltip: 'Adı düzenle',
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () => setState(() => _editing = true),
                  ),
              ],
            ),
            if (_editing) ...[
              const SizedBox(height: 16),
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    AppTextField(
                      label: 'Ad',
                      controller: _name,
                      validator: displayNameError,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: AppButton(
                            label: 'Vazgeç',
                            variant: AppButtonVariant.secondary,
                            onPressed: () => setState(() => _editing = false),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: AppButton(label: 'Kaydet', onPressed: _save),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
            if (widget.pregnancy case final p?) ...[
              const SizedBox(height: 20),
              _PregnancyCard(summary: p),
            ],
            if (pregnancyRows.isNotEmpty) ...[
              const SizedBox(height: 24),
              const Eyebrow('Gebelik'),
              const SizedBox(height: 12),
              _Group(rows: pregnancyRows),
            ],
            const SizedBox(height: 24),
            const Eyebrow('Gizlilik ve veri'),
            const SizedBox(height: 12),
            _Group(
              rows: [
                _Row(
                  icon: Icons.verified_user_outlined,
                  tone: IconBadgeTone.mint,
                  title: 'Açık rıza',
                  subtitle: consent,
                ),
                if (widget.hasConsent && widget.onWithdrawConsent != null)
                  _Row(
                    icon: Icons.refresh,
                    tone: IconBadgeTone.sand,
                    title: 'Rızamı geri al',
                    subtitle: 'Onay adımı sorulur',
                    danger: true,
                    onTap: widget.onWithdrawConsent,
                  ),
              ],
            ),
            if (settingsRows.isNotEmpty) ...[
              const SizedBox(height: 24),
              const Eyebrow('Ayarlar'),
              const SizedBox(height: 12),
              _Group(rows: settingsRows),
            ],
            const SizedBox(height: 24),
            widget.signOutButton,
            const SizedBox(height: 16),
            Text(
              Disclaimers.general,
              style: theme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _PregnancyCard extends StatelessWidget {
  const _PregnancyCard({required this.summary});

  final ProfilePregnancySummary summary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final s = summary;
    Widget fact(String label, String value) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: theme.bodySmall),
        Text(value, style: theme.titleSmall),
      ],
    );
    return AppCard(
      tone: AppCardTone.peach,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(child: Eyebrow('Gebeliğin')),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${s.trimester}. trimester',
                  style: theme.labelMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            s.days > 0 ? '${s.weeks} hafta ${s.days} gün' : '${s.weeks} hafta',
            style: theme.headlineSmall?.copyWith(fontFamily: 'Fraunces'),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (s.lmp case final lmp?)
                Expanded(child: fact('Son adet tarihi', _turkishDate(lmp))),
              Expanded(child: fact('Tahmini doğum', _turkishDate(s.edd))),
            ],
          ),
        ],
      ),
    );
  }
}

class _Row {
  const _Row({
    required this.icon,
    required this.tone,
    required this.title,
    required this.subtitle,
    this.onTap,
    this.danger = false,
  });

  final IconData icon;
  final IconBadgeTone tone;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final bool danger;
}

class _Group extends StatelessWidget {
  const _Group({required this.rows});

  final List<_Row> rows;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (final (i, r) in rows.indexed) ...[
            if (i > 0) const Divider(height: 1),
            InkWell(
              onTap: r.onTap,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    IconBadge(icon: r.icon, tone: r.tone),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            r.title,
                            style: theme.titleMedium?.copyWith(
                              color: r.danger ? AppColors.error : null,
                            ),
                          ),
                          Text(r.subtitle, style: theme.bodySmall),
                        ],
                      ),
                    ),
                    if (r.onTap != null)
                      const Icon(Icons.chevron_right, color: AppColors.muted),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
