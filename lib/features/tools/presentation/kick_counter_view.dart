import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/big_circle_button.dart';
import '../../../core/widgets/disclaimer_text.dart';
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

    // Yeni tasarım (PNG 31): sayı ekranın kahramanı, altında süre kartı,
    // büyük "Tekme" düğmesi. Zaman şeridi çizilmez: model tekme zamanlarını
    // tutmuyor (yalnızca sayı ve ilk tekme anı; plan YT6.1).
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            // Dekoratif büyük sayı: yazı ölçeği sınırlı (plan §5.3-4).
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.15,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                transitionBuilder: (child, animation) =>
                    ScaleTransition(scale: animation, child: child),
                child: Text(
                  '${_state.count}',
                  key: ValueKey(_state.count),
                  style: theme.textTheme.displayLarge?.copyWith(
                    fontSize: 128,
                    letterSpacing: -3,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
          ),
          Center(
            child: Text('Tekme sayısı', style: theme.textTheme.titleMedium),
          ),
          const SizedBox(height: 16),
          AppCard(
            child: Text(
              elapsed == null
                  ? 'İlk tekmede süre başlar'
                  : 'Süre: ${formatClock(elapsed)}',
              key: const Key('kick-elapsed'),
              style: theme.textTheme.headlineSmall?.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Center(
            child: BigCircleButton(label: 'Tekme', size: 168, onPressed: _add),
          ),
          if (_state.count > 0) ...[
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: 'Geri al',
                    icon: Icons.undo,
                    variant: AppButtonVariant.secondary,
                    onPressed: () => setState(() {
                      _state = _state.undo();
                      widget.onChanged?.call(_state);
                      if (_state.count == 0) _stopTicker();
                    }),
                  ),
                ),
                const SizedBox(width: 12),
                // Sıfırla soluk: yanlışlıkla basılmasın (PNG 31 notu).
                Expanded(
                  child: AppButton(
                    label: 'Sıfırla',
                    variant: AppButtonVariant.text,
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
          const DisclaimerText(KickCounterView.note),
        ],
      ),
    );
  }
}
