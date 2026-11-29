import 'package:flutter/material.dart';

import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/icon_badge.dart';
import '../../../app/theme.dart';
import '../../../core/widgets/info_banner.dart';
import '../../content/domain/disclaimers.dart';
import '../domain/consent_texts.dart';

class ConsentView extends StatefulWidget {
  const ConsentView({
    super.key,
    required this.onAccept,
    required this.onSignOut,
    this.isSubmitting = false,
    this.errorMessage,
  });

  final VoidCallback onAccept;
  final VoidCallback onSignOut;
  final bool isSubmitting;
  final String? errorMessage;

  @override
  State<ConsentView> createState() => _ConsentViewState();
}

class _ConsentViewState extends State<ConsentView> {
  bool _checked = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 24),
            Row(
              children: [
                const IconBadge(
                  icon: Icons.verified_user_outlined,
                  color: AppColors.aqua,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    consentTitle,
                    style: theme.textTheme.headlineSmall,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const InfoBanner(
              text: Disclaimers.studentProject,
              tone: InfoBannerTone.warning,
            ),
            const SizedBox(height: 16),
            AppCard(
              padding: const EdgeInsets.all(20),
              child: Text(consentBody, style: theme.textTheme.bodyLarge),
            ),
            const SizedBox(height: 16),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: _checked,
              onChanged: widget.isSubmitting
                  ? null
                  : (value) => setState(() => _checked = value ?? false),
              title: const Text(consentCheckboxLabel),
            ),
            if (widget.errorMessage != null) ...[
              const SizedBox(height: 8),
              Semantics(
                liveRegion: true,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.error_outline, color: theme.colorScheme.error),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        widget.errorMessage!,
                        style: TextStyle(color: theme.colorScheme.error),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 16),
            AppButton(
              label: 'Onayla',
              isLoading: widget.isSubmitting,
              onPressed: _checked ? widget.onAccept : null,
            ),
            const SizedBox(height: 12),
            AppButton(
              label: 'Çıkış yap',
              variant: AppButtonVariant.secondary,
              onPressed: widget.isSubmitting ? null : widget.onSignOut,
            ),
          ],
        ),
      ),
    );
  }
}
