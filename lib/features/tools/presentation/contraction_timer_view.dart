import 'dart:async';

import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/icon_badge.dart';
import '../../../core/widgets/info_banner.dart';
import '../domain/contraction_timer.dart';

/// Kasılma zamanlayıcısı. Süreleri ve aralıkları gösterir, yorumlamaz.
/// Biten kasılmalar bu telefonda tutulur; "Sıfırla" siler.
class ContractionTimerView extends StatefulWidget {
  const ContractionTimerView({
    super.key,
    required this.now,
    this.initial = const ContractionTimerState(),
    this.onChanged,
  });

  /// Saat kaynağı (`clockProvider`'dan gelir).
  final DateTime Function() now;

  /// Açılışta gösterilen kayıtlar (saklanan geçmiş).
  final ContractionTimerState initial;

  /// Kayıtlar değişince (kasılma bitti, sıfırla) çağrılır.
  final void Function(ContractionTimerState state)? onChanged;

  static const note =
      'Kayıtlar bu telefonda tutulur, istediğinde Sıfırla ile silebilirsin. '
      'Süreleri ve aralıkları doktorunla paylaşabilirsin. '
      "Endişen varsa doktorunu ya da 112'yi ara.";

  @override
  State<ContractionTimerView> createState() => _ContractionTimerViewState();
}

class _ContractionTimerViewState extends State<ContractionTimerView> {
  late ContractionTimerState _state = widget.initial;
  Timer? _ticker;

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  void _toggle() {
    setState(() {
      if (_state.isRunning) {
        _ticker?.cancel();
        _state = _state.stop(widget.now());
        widget.onChanged?.call(_state);
      } else {
        _state = _state.start(widget.now());
        _ticker = Timer.periodic(
          const Duration(seconds: 1),
          (_) => setState(() {}),
        );
      }
    });
  }

  void _reset() {
    _ticker?.cancel();
    setState(() => _state = _state.reset());
    widget.onChanged?.call(_state);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final running = _state.isRunning;
    final live = running
        ? widget.now().difference(_state.activeStart!)
        : Duration.zero;
    final records = _state.records;
    final avgDuration = _state.averageDuration;
    final avgInterval = _state.averageInterval;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          AppCard(
            color: running ? AppColors.peach : AppColors.butter,
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Text(
                  running ? 'Kasılma sürüyor' : 'Hazır',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  formatShortDuration(live),
                  key: const Key('contraction-live'),
                  style: theme.textTheme.headlineMedium?.copyWith(fontSize: 48),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: AppButton(
                    label: running ? 'Kasılma bitti' : 'Kasılma başladı',
                    onPressed: _toggle,
                  ),
                ),
              ],
            ),
          ),
          if (records.isNotEmpty) ...[
            const SizedBox(height: 16),
            AppCard(
              color: AppColors.aqua,
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Expanded(
                    child: _Stat(label: 'Kasılma', value: '${records.length}'),
                  ),
                  Expanded(
                    child: _Stat(
                      label: 'Ort. süre',
                      value: formatShortDuration(avgDuration!),
                    ),
                  ),
                  Expanded(
                    child: _Stat(
                      label: 'Ort. aralık',
                      value: avgInterval == null
                          ? '-'
                          : formatShortDuration(avgInterval),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            for (var i = records.length - 1; i >= 0; i--)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: AppCard(
                  child: Row(
                    children: [
                      const IconBadge(icon: Icons.timer_outlined),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${i + 1}. kasılma · '
                              '${formatShortDuration(records[i].duration)}',
                              style: theme.textTheme.titleMedium,
                            ),
                            Text(
                              _intervalText(_state.intervalBefore(i)),
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 8),
            AppButton(
              label: 'Sıfırla',
              variant: AppButtonVariant.secondary,
              onPressed: _reset,
            ),
          ],
          const SizedBox(height: 16),
          const InfoBanner(text: ContractionTimerView.note),
        ],
      ),
    );
  }

  String _intervalText(Duration? interval) => interval == null
      ? 'İlk kasılma'
      : 'Öncekinden ${formatShortDuration(interval)} sonra başladı';
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(value, style: theme.textTheme.headlineSmall),
        const SizedBox(height: 4),
        Text(label, style: theme.textTheme.bodySmall),
      ],
    );
  }
}
