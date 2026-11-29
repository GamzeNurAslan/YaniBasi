import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/time/clock.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/error_state.dart';
import '../domain/pregnancy.dart';
import 'active_pregnancy_controller.dart';
import 'end_pregnancy_dialog.dart';
import 'onboarding_view.dart';

/// `/profil/gebelik`: tarihleri düzenler ya da takibi sonlandırır.
/// Sonlandırınca yönlendirme (`redirect.dart`) kullanıcıyı `/baslangic`'a götürür.
class PregnancyEditScreen extends ConsumerStatefulWidget {
  const PregnancyEditScreen({super.key, this.onSaved});

  /// Tarihler kaydedilince çağrılır (router `/profil`'e döner).
  final VoidCallback? onSaved;

  @override
  ConsumerState<PregnancyEditScreen> createState() =>
      _PregnancyEditScreenState();
}

class _PregnancyEditScreenState extends ConsumerState<PregnancyEditScreen> {
  // Gönderim sırasında durum yüklemeye döner; formun kaybolmaması için son
  // bilinen gebelik tutulur.
  Pregnancy? _last;

  Future<void> _save(OnboardingInput input) async {
    final controller = ref.read(activePregnancyProvider.notifier);
    await controller.updateDates(
      lmpDate: input.lmpDate,
      doctorDueDate: input.doctorDueDate,
    );
    if (!mounted || ref.read(activePregnancyProvider).hasError) return;
    widget.onSaved?.call();
  }

  Future<void> _end() async {
    final status = await askEndPregnancy(context);
    if (status == null || !mounted) return;
    await ref
        .read(activePregnancyProvider.notifier)
        .end(status: status, endedOn: ref.read(clockProvider).today());
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(activePregnancyProvider);
    final today = ref.watch(clockProvider).today();
    _last = state.value ?? _last;
    final pregnancy = _last;

    return Scaffold(
      appBar: AppBar(title: const Text('Gebelik bilgileri')),
      body: pregnancy == null
          // Hiç yüklenemediyse sonsuz gösterge değil, hata ve "Tekrar dene"
          // (BT6.1 bulgu B2).
          ? state.hasError
                ? ErrorState(
                    message: userMessageOf(state.error!),
                    onRetry: () => ref.invalidate(activePregnancyProvider),
                  )
                : const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Expanded(
                  child: OnboardingView(
                    today: today,
                    showNameField: false,
                    submitLabel: 'Kaydet',
                    initialLmpDate: pregnancy.lmpDate,
                    initialDoctorDueDate: pregnancy.doctorDueDate,
                    isSubmitting: state.isLoading,
                    errorMessage: state.hasError
                        ? userMessageOf(state.error!)
                        : null,
                    onSubmit: _save,
                    // PNG 21: sonlandırma en altta, ayırıcıyla ayrık (kazara
                    // dokunulmasın); ana eylem alt çubukta "Kaydet".
                    footer: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 24),
                        const Divider(height: 1),
                        const SizedBox(height: 24),
                        Text(
                          'Doğum gerçekleştiyse ya da bu takibi kapatmak '
                          'istiyorsan. İstediğin zaman yeni bir takip '
                          'başlatabilirsin.',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 16),
                        AppButton(
                          label: 'Gebelik takibini sonlandır',
                          variant: AppButtonVariant.danger,
                          onPressed: state.isLoading ? null : _end,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
