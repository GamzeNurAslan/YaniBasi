import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/widgets/async_value_view.dart';
import '../domain/symptom_log.dart';
import 'symptom_list_view.dart';
import 'symptoms_controller.dart';

/// `/takip/belirti`: belirti günlüğü listesi ve silme.
class SymptomsScreen extends ConsumerStatefulWidget {
  const SymptomsScreen({super.key, this.onAdd});

  final VoidCallback? onAdd;

  @override
  ConsumerState<SymptomsScreen> createState() => _SymptomsScreenState();
}

class _SymptomsScreenState extends ConsumerState<SymptomsScreen> {
  Future<void> _delete(SymptomLog item) async {
    await ref.read(symptomActionsControllerProvider.notifier).delete(item.id);
    if (!mounted) return;
    final state = ref.read(symptomActionsControllerProvider);
    if (state.hasError) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(userMessageOf(state.error!))));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Belirti günlüğü')),
      body: AsyncValueView<List<SymptomLog>>(
        value: ref.watch(symptomsProvider),
        onRetry: () => ref.invalidate(symptomsProvider),
        // Boş durum ve uyarı metni görünümün kendisinde.
        data: (items) => SymptomListView(
          items: items,
          onAdd: () => widget.onAdd?.call(),
          onDelete: _delete,
        ),
      ),
    );
  }
}
