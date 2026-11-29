import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/empty_state.dart';
import '../../auth/data/auth_repository.dart';
import '../../auth/presentation/sign_out_button.dart';
import '../../pregnancy/presentation/active_pregnancy_controller.dart';
import '../../pregnancy/presentation/pregnancy_summary_provider.dart';
import '../../tools/presentation/tools_providers.dart';
import '../domain/profile.dart';
import 'profile_controller.dart';
import 'profile_view.dart';
import 'withdraw_consent_dialog.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileControllerProvider);
    final email = ref.watch(authRepositoryProvider).currentEmail;
    final age = ref.watch(pregnancySummaryProvider).value;
    final lmp = ref.watch(activePregnancyProvider).value?.lmpDate;
    final contact = ref.watch(emergencyContactProvider).value;

    return Scaffold(
      body: AsyncValueView<Profile?>(
        value: profile,
        isEmpty: (p) => p == null,
        empty: const EmptyState(message: 'Profil bulunamadı.'),
        onRetry: () => ref.invalidate(profileControllerProvider),
        data: (p) => ProfileView(
          displayName: p!.displayName,
          email: email,
          hasConsent: p.healthDataConsentAt != null,
          consentAt: p.healthDataConsentAt,
          consentVersion: p.consentVersion,
          pregnancy: age == null
              ? null
              : (
                  weeks: age.weeks,
                  days: age.days,
                  trimester: age.trimester,
                  lmp: lmp,
                  edd: age.edd,
                ),
          signOutButton: const SignOutButton(),
          onEditPregnancy: () => context.go('/profil/gebelik'),
          onOpenReport: () => context.go('/ana-sayfa/rapor'),
          onOpenEmergencyContact: () => context.go('/araclar/yakin'),
          onOpenReminders: () => context.go('/araclar/su'),
          onOpenConnectedSources: () => context.go('/profil/baglantilar'),
          emergencyContactName: contact?.name,
          onWithdrawConsent: () => _confirmWithdraw(context, ref),
          onSaveDisplayName: (name) async {
            try {
              await ref
                  .read(profileControllerProvider.notifier)
                  .updateDisplayName(name);
            } catch (e) {
              if (!context.mounted) return;
              ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text(userMessageOf(e))));
            }
          },
        ),
      ),
    );
  }

  Future<void> _confirmWithdraw(BuildContext context, WidgetRef ref) async {
    final confirmed = await confirmWithdrawConsent(context);
    if (!confirmed || !context.mounted) return;
    try {
      await ref.read(profileControllerProvider.notifier).withdrawConsent();
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(userMessageOf(e))));
    }
  }
}
