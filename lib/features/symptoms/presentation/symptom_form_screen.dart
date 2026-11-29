import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/time/clock.dart';
import '../domain/symptom_input.dart';
import 'symptom_form_view.dart';
import 'symptoms_controller.dart';

/// `/takip/belirti/yeni`.
class SymptomFormScreen extends ConsumerStatefulWidget {
  const SymptomFormScreen({super.key, this.onSaved, this.onOpenDangerSigns});

  /// Kayıt başarılı olunca çağrılır (router listeye döner).
  final VoidCallback? onSaved;

  /// Şiddet 4–5'teki uyarı kutusundaki bağlantı (YT7).
  final VoidCallback? onOpenDangerSigns;

  @override
  ConsumerState<SymptomFormScreen> createState() => _SymptomFormScreenState();
}

class _SymptomFormScreenState extends ConsumerState<SymptomFormScreen> {
  // Denetleyici listeyle ortak; listedeki eski silme hatası burada gösterilmez.
  bool _attempted = false;

  Future<void> _save(SymptomInput input) async {
    setState(() => _attempted = true);
    await ref.read(symptomActionsControllerProvider.notifier).create(input);
    if (!mounted || ref.read(symptomActionsControllerProvider).hasError) {
      return;
    }
    widget.onSaved?.call();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(symptomActionsControllerProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Belirti ekle')),
      body: SymptomFormView(
        now: ref.watch(clockProvider).now(),
        isSubmitting: state.isLoading,
        errorMessage: _attempted && state.hasError
            ? userMessageOf(state.error!)
            : null,
        onSubmit: _save,
        onOpenDangerSigns: widget.onOpenDangerSigns,
      ),
    );
  }
}
