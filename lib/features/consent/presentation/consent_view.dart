import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/bottom_action_bar.dart';
import '../../../core/widgets/icon_badge.dart';
import '../../../core/widgets/info_banner.dart';
import '../../../core/widgets/step_progress.dart';
import '../../auth/presentation/auth_form_layout.dart' show signUpStepLabels;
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

  static const _icons = [
    (Icons.description_outlined, IconBadgeTone.peach),
    (Icons.place_outlined, IconBadgeTone.sky),
    (Icons.visibility_outlined, IconBadgeTone.mint),
    (Icons.refresh, IconBadgeTone.honey),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Expanded(
          child: SafeArea(
            bottom: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 4),
                  const StepProgress(current: 1, labels: signUpStepLabels),
                  const SizedBox(height: 24),
                  Text(consentTitle, style: theme.textTheme.headlineMedium),
                  const SizedBox(height: 8),
                  Text(
                    'Devam etmeden önce neyi, nerede, kimin için '
                    'sakladığımızı bil.',
                    style: theme.textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 20),
                  AppCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        for (var i = 0; i < consentSummary.length; i++) ...[
                          if (i > 0) const Divider(),
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                IconBadge(
                                  icon: _icons[i].$1,
                                  tone: _icons[i].$2,
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        consentSummary[i].question,
                                        style: theme.textTheme.titleMedium,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        consentSummary[i].answer,
                                        style: theme.textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Theme(
                    data: theme.copyWith(dividerColor: Colors.transparent),
                    child: ExpansionTile(
                      tilePadding: EdgeInsets.zero,
                      childrenPadding: const EdgeInsets.only(bottom: 12),
                      shape: const Border(),
                      collapsedShape: const Border(),
                      title: Text(
                        'Tam metni oku',
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                      children: [
                        AppCard(
                          tone: AppCardTone.sand,
                          child: Text(
                            consentBody,
                            style: theme.textTheme.bodyLarge,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  const InfoBanner(
                    text: Disclaimers.studentProject,
                    tone: InfoBannerTone.note,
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
                          Icon(
                            Icons.error_outline,
                            color: theme.colorScheme.error,
                          ),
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
                  const SizedBox(height: 8),
                  AppButton(
                    label: 'Çıkış yap',
                    variant: AppButtonVariant.secondary,
                    onPressed: widget.isSubmitting ? null : widget.onSignOut,
                  ),
                ],
              ),
            ),
          ),
        ),
        BottomActionBar(
          child: AppButton(
            label: 'Onayla',
            isLoading: widget.isSubmitting,
            onPressed: _checked ? widget.onAccept : null,
          ),
        ),
      ],
    );
  }
}
