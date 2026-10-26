import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/empty_state.dart';
import '../../auth/data/auth_repository.dart';
import '../../auth/presentation/sign_out_button.dart';
import '../domain/profile.dart';
import 'profile_controller.dart';
import 'profile_view.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileControllerProvider);
    final email = ref.watch(authRepositoryProvider).currentEmail;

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
          signOutButton: const SignOutButton(),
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
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Rızanı geri almak istiyor musun?'),
        content: const Text(
          'Rızanı geri alırsan uygulamayı kullanmaya devam etmek için '
          'yeniden onay vermen gerekir.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Vazgeç'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Rızamı geri al'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    try {
      await ref.read(profileControllerProvider.notifier).withdrawConsent();
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(userMessageOf(e))));
    }
  }
}
