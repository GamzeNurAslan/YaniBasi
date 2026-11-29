import 'dart:async';

import 'package:flutter/material.dart';

import '../../../app/theme.dart';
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

  Duration _since(DateTime at) {
    final d = widget.now().difference(at);
    return d.isNegative ? Duration.zero : d;
  }

  void _stopTicker() {
    _ticker?.cancel();
    _ticker = null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final elapsed = _state.elapsed(widget.now());

    // Yeni tasarım (PNG 31): sayı ekranın kahramanı, altında süre kartı ve
    // zaman şeridi, büyük "Tekme" düğmesi.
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  elapsed == null
                      ? 'İlk tekmede süre başlar'
                      : 'Süre: ${formatClock(elapsed)}',
                  key: const Key('kick-elapsed'),
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                // Zaman şeridi (PNG 31): tekmeler ne zaman geldi; yorum yok.
                if (_state.startedAt case final start?
                    when _state.kicks.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  KickTimeline(
                    start: start,
                    now: widget.now(),
                    kicks: _state.kicks,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Son tekme ${formatClock(_since(_state.kicks.last))} önce',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ],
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

/// Tekme zaman şeridi: ilk tekmeden şimdiye yatay çizgi; her tekme bir nokta,
/// kil dikey çizgi "şimdi". Görsel; ekran okuyucuya tekme sayısını söyler.
class KickTimeline extends StatelessWidget {
  const KickTimeline({
    super.key,
    required this.start,
    required this.now,
    required this.kicks,
  });

  final DateTime start;
  final DateTime now;
  final List<DateTime> kicks;

  @override
  Widget build(BuildContext context) {
    final span = now.difference(start).inMilliseconds;
    double at(DateTime t) {
      if (span <= 0) return 1;
      return (t.difference(start).inMilliseconds / span).clamp(0.0, 1.0);
    }

    return Semantics(
      container: true,
      label: 'Zaman şeridi, ${kicks.length} tekme',
      excludeSemantics: true,
      child: SizedBox(
        height: 20,
        child: LayoutBuilder(
          builder: (context, constraints) {
            const dot = 10.0;
            final width = constraints.maxWidth - dot;
            return Stack(
              alignment: Alignment.centerLeft,
              children: [
                Positioned(
                  left: 0,
                  right: 0,
                  child: Container(height: 1, color: AppColors.stone),
                ),
                for (final k in kicks)
                  Positioned(
                    left: width * at(k),
                    child: Container(
                      width: dot,
                      height: dot,
                      decoration: const BoxDecoration(
                        color: AppColors.deep,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                Positioned(
                  left: width + dot / 2 - 1,
                  top: 0,
                  bottom: 0,
                  child: Container(width: 2, color: AppColors.clay),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
