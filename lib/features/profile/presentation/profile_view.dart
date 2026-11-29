import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/icon_badge.dart';
import '../../content/domain/disclaimers.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/section_header.dart';
import '../../auth/domain/auth_validators.dart';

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

class ProfileView extends StatefulWidget {
  const ProfileView({
    super.key,
    this.displayName,
    this.email,
    required this.hasConsent,
    this.consentAt,
    required this.onSaveDisplayName,
    this.onEditPregnancy,
    this.onWithdrawConsent,
    required this.signOutButton,
  });

  final String? displayName;
  final String? email;
  final bool hasConsent;
  final DateTime? consentAt;
  final Future<void> Function(String name) onSaveDisplayName;
  final VoidCallback? onEditPregnancy;
  final VoidCallback? onWithdrawConsent;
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
    final theme = Theme.of(context);
    final consent = widget.hasConsent && widget.consentAt != null
        ? "Açık rıza: ${_turkishDate(widget.consentAt!)}'da verildi"
        : widget.hasConsent
        ? 'Açık rıza verildi'
        : 'Açık rıza henüz verilmedi.';
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Profil', style: theme.textTheme.headlineSmall),
            const SizedBox(height: 24),
            AppCard(
              color: AppColors.peach,
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      IconBadge(icon: Icons.person_outline),
                      SizedBox(width: 16),
                      Expanded(child: SectionHeader(title: 'Hesabın')),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (_editing)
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
                                  onPressed: () =>
                                      setState(() => _editing = false),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: AppButton(
                                  label: 'Kaydet',
                                  onPressed: _save,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    )
                  else
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            widget.displayName ?? 'Adını ekle',
                            style: theme.textTheme.titleMedium,
                          ),
                        ),
                        IconButton(
                          tooltip: 'Adı düzenle',
                          icon: const Icon(Icons.edit_outlined),
                          onPressed: () => setState(() => _editing = true),
                        ),
                      ],
                    ),
                  if (widget.email != null) ...[
                    const SizedBox(height: 8),
                    Text(widget.email!),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
            AppCard(
              color: AppColors.butter,
              padding: const EdgeInsets.all(20),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const IconBadge(icon: Icons.verified_user_outlined),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(consent),
                        if (widget.hasConsent &&
                            widget.onWithdrawConsent != null)
                          TextButton(
                            onPressed: widget.onWithdrawConsent,
                            child: const Text('Rızamı geri al'),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (widget.onEditPregnancy != null) ...[
              const SizedBox(height: 16),
              AppButton(
                label: 'Gebelik bilgilerini düzenle',
                variant: AppButtonVariant.secondary,
                onPressed: widget.onEditPregnancy,
              ),
            ],
            const SizedBox(height: 16),
            widget.signOutButton,
            const SizedBox(height: 24),
            Text(Disclaimers.general, style: theme.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
