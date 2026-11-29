import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_text_field.dart';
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
      EmergencyContact(name: _name.text.trim(), phone: _phone.text.trim()),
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
              color: AppColors.peach,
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
                    label: '${contact.name} kişisini ara',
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
                      if (mounted) setState(() => _editing = true);
                    },
                  ),
                ),
              ],
            ),
          ],
          if (_editing)
            AppCard(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Yakın kişi', style: theme.textTheme.titleLarge),
                    const SizedBox(height: 16),
                    AppTextField(
                      label: 'Adı',
                      controller: _name,
                      validator: contactNameError,
                      maxLength: 40,
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      label: 'Telefon',
                      controller: _phone,
                      validator: contactPhoneError,
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.done,
                    ),
                    const SizedBox(height: 16),
                    AppButton(label: 'Kaydet', onPressed: _save),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 16),
          const InfoBanner(text: EmergencyContactView.note),
        ],
      ),
    );
  }
}
