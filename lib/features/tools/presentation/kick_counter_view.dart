import 'dart:async';

import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/info_banner.dart';
import '../domain/kick_counter.dart';

/// Bebek tekmesi sayacı. Sayı ve süre gösterir, yorumlamaz. Sayı bu telefonda
/// tutulur ve ertesi gün sıfırlanır.
class KickCounterView extends StatefulWidget {
  const KickCounterView({
    super.key,
    required this.now,
    this.initial = const KickCounterState(),
    this.onChanged,
  });

  final DateTime Function() now;

  /// Açılışta gösterilen sayaç (bugün saklanan).
  final KickCounterState initial;

  /// Sayaç değişince çağrılır.
  final void Function(KickCounterState state)? onChanged;

  static const note =
      'Sayı bu telefonda tutulur ve ertesi gün sıfırlanır. Bebeğinin '
      "hareketlerinde değişiklik fark edersen doktorunla konuş ya da 112'yi ara.";

  @override
  State<KickCounterView> createState() => _KickCounterViewState();
}

class _KickCounterViewState extends State<KickCounterView> {
  late KickCounterState _state = widget.initial;
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    if (_state.count > 0) {
      _ticker = Timer.periodic(
        const Duration(seconds: 1),
        (_) => setState(() {}),
      );
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  void _add() {
    setState(() {
      _state = _state.add(widget.now());
      widget.onChanged?.call(_state);
      _ticker ??= Timer.periodic(
        const Duration(seconds: 1),
        (_) => setState(() {}),
      );
    });
  }

  void _stopTicker() {
    _ticker?.cancel();
    _ticker = null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final elapsed = _state.elapsed(widget.now());

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          AppCard(
            color: AppColors.peach,
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Text('Tekme sayısı', style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  transitionBuilder: (child, animation) =>
                      ScaleTransition(scale: animation, child: child),
                  child: Text(
                    '${_state.count}',
                    key: ValueKey(_state.count),
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontSize: 64,
                    ),
                  ),
                ),
                Text(
                  elapsed == null
                      ? 'İlk tekmede süre başlar'
                      : 'Süre: ${formatClock(elapsed)}',
                  key: const Key('kick-elapsed'),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: AppButton(label: 'Tekme', onPressed: _add),
                ),
              ],
            ),
          ),
          if (_state.count > 0) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: 'Geri al',
                    variant: AppButtonVariant.secondary,
                    onPressed: () => setState(() {
                      _state = _state.undo();
                      widget.onChanged?.call(_state);
                      if (_state.count == 0) _stopTicker();
                    }),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: AppButton(
                    label: 'Sıfırla',
                    variant: AppButtonVariant.secondary,
                    onPressed: () => setState(() {
                      _stopTicker();
                      _state = _state.reset();
                      widget.onChanged?.call(_state);
                    }),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          const InfoBanner(text: KickCounterView.note),
        ],
      ),
    );
  }
}
