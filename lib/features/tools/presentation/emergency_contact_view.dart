import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/eyebrow.dart';
import '../../../core/widgets/icon_badge.dart';
import '../../../core/widgets/info_banner.dart';
import '../domain/local_models.dart';

/// Yakın kişi: kaydet, tek dokunuşla ara, sil. Bilgi yalnızca cihazda tutulur.
class EmergencyContactView extends StatefulWidget {
  const EmergencyContactView({
    super.key,
    required this.contact,
    required this.onSave,
    required this.onClear,
    required this.onCall,
  });

  final EmergencyContact? contact;
  final Future<void> Function(EmergencyContact contact) onSave;
  final Future<void> Function() onClear;
  final void Function(EmergencyContact contact) onCall;

  static const note =
      'Bu bilgi yalnızca bu telefonda tutulur, hiçbir yere gönderilmez. '
      'Acil durumda önce 112\'yi ara.';

  @override
  State<EmergencyContactView> createState() => _EmergencyContactViewState();
}

class _EmergencyContactViewState extends State<EmergencyContactView> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.contact?.name ?? '');
  late final _phone = TextEditingController(text: widget.contact?.phone ?? '');
  late String? _relation = widget.contact?.relation;
  late bool _editing = widget.contact == null;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    await widget.onSave(
      EmergencyContact(
        name: _name.text.trim(),
        phone: _phone.text.trim(),
        relation: _relation,
      ),
    );
    if (mounted) setState(() => _editing = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final contact = widget.contact;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (contact != null && !_editing)
            AppCard(
              tone: AppCardTone.peach,
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const IconBadge(icon: Icons.person_outline),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              contact.name,
                              style: theme.textTheme.titleLarge,
                            ),
                            Text(contact.phone),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  AppButton(
                    label: contact.callLabel,
                    onPressed: () => widget.onCall(contact),
                  ),
                ],
              ),
            ),
          if (contact != null && !_editing) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: 'Düzenle',
                    variant: AppButtonVariant.secondary,
                    onPressed: () => setState(() => _editing = true),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: AppButton(
                    label: 'Kaldır',
                    variant: AppButtonVariant.secondary,
                    onPressed: () async {
                      await widget.onClear();
                      _name.clear();
                      _phone.clear();
                      _relation = null;
                      if (mounted) setState(() => _editing = true);
                    },
                  ),
                ),
              ],
            ),
          ],
          // PNG 36: açıklama, ad, yakınlık çipleri, telefon, önizleme.
          // "Rehberden seç" paket gerektirir: çizilmedi.
          if (_editing)
            Form(
              key: _formKey,
              onChanged: () => setState(() {}),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    "Acil durumda 112'nin hemen yanında, tek dokunuşla "
                    'arayabileceğin kişi.',
                    style: theme.textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 20),
                  AppTextField(
                    label: 'Adı',
                    controller: _name,
                    validator: contactNameError,
                    maxLength: 40,
                    textInputAction: TextInputAction.next,
                    prefixIcon: Icons.person_outline,
                  ),
                  const SizedBox(height: 16),
                  Text('Yakınlığı', style: theme.textTheme.titleSmall),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final r in EmergencyContact.relations)
                        ChoiceChip(
                          label: Text(r),
                          selected: _relation == r,
                          onSelected: (selected) =>
                              setState(() => _relation = selected ? r : null),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    label: 'Telefon',
                    controller: _phone,
                    validator: contactPhoneError,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.done,
                    prefixIcon: Icons.phone_outlined,
                  ),
                  const SizedBox(height: 24),
                  const Eyebrow('Böyle görünecek'),
                  const SizedBox(height: 8),
                  _Preview(
                    label: _name.text.trim().isEmpty
                        ? 'Yakınını ekle'
                        : EmergencyContact(
                            name: _name.text.trim(),
                            phone: '',
                            relation: _relation,
                          ).callLabel,
                  ),
                  const SizedBox(height: 16),
                  AppButton(label: 'Kaydet', onPressed: _save),
                ],
              ),
            ),
          const SizedBox(height: 16),
          const InfoBanner(
            text: EmergencyContactView.note,
            tone: InfoBannerTone.outline,
            icon: Icons.shield_outlined,
          ),
        ],
      ),
    );
  }
}

/// Araçlar acil kartının küçük kopyası (yalnızca görünüm; dokunulmaz).
class _Preview extends StatelessWidget {
  const _Preview({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    Widget pill(IconData icon, String text, {required bool filled}) =>
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: filled ? AppColors.white : null,
            borderRadius: BorderRadius.circular(14),
            border: filled
                ? null
                : Border.all(color: AppColors.white.withValues(alpha: 0.4)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 18,
                color: filled ? AppColors.deep : AppColors.white,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.titleSmall?.copyWith(
                    color: filled ? AppColors.deep : AppColors.white,
                  ),
                ),
              ),
            ],
          ),
        );
    return ExcludeSemantics(
      child: AppCard(
        tone: AppCardTone.dark,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Acil durumda tek dokunuş',
              style: theme.titleSmall?.copyWith(color: AppColors.white),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                pill(Icons.phone_outlined, '112', filled: true),
                const SizedBox(width: 8),
                Expanded(
                  child: pill(Icons.phone_outlined, label, filled: false),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
