import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/time/clock.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../profile/domain/profile.dart';
import '../../profile/presentation/profile_controller.dart';
import 'active_pregnancy_controller.dart';
import 'onboarding_view.dart';

/// `/baslangic`: ad ve gebelik tarihi alır. Kayıttan sonra yönlendirme
/// (`redirect.dart`) kullanıcıyı ana sayfaya götürür.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  String? _nameError;
  bool _savingName = false;

  Future<void> _submit(OnboardingInput input, Profile? profile) async {
    setState(() {
      _nameError = null;
      _savingName = true;
    });

    if (input.displayName != profile?.displayName?.trim()) {
      try {
        await ref
            .read(profileControllerProvider.notifier)
            .updateDisplayName(input.displayName);
      } catch (e) {
        if (!mounted) return;
        setState(() {
          _nameError = userMessageOf(e);
          _savingName = false;
        });
        return;
      }
    }

    if (!mounted) return;
    setState(() => _savingName = false);
    await ref
        .read(activePregnancyProvider.notifier)
        .create(lmpDate: input.lmpDate, doctorDueDate: input.doctorDueDate);
  }

  @override
  Widget build(BuildContext context) {
    final pregnancy = ref.watch(activePregnancyProvider);
    final today = ref.watch(clockProvider).today();

    return Scaffold(
      body: AsyncValueView<Profile?>(
        value: ref.watch(profileControllerProvider),
        onRetry: () => ref.invalidate(profileControllerProvider),
        data: (profile) => OnboardingView(
          today: today,
          initialDisplayName: profile?.displayName,
          isSubmitting: _savingName || pregnancy.isLoading,
          errorMessage:
              _nameError ??
              (pregnancy.hasError ? userMessageOf(pregnancy.error!) : null),
          onSubmit: (input) => _submit(input, profile),
        ),
      ),
    );
  }
}
