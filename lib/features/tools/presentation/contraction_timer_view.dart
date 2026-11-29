import 'dart:async';

import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/big_circle_button.dart';
import '../../../core/widgets/disclaimer_text.dart';
import '../../../core/widgets/eyebrow.dart';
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

    // Yeni tasarım (PNG 30): üstte üç istatistik, ortada büyük düğme, altta
    // kasılma listesi. Sayılar renksiz (`deep`), yorum yok.
    Widget row({
      required String title,
      required String subtitle,
      required bool live,
    }) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: live ? AppColors.clay : AppColors.pebble,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleMedium),
                Text(subtitle, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
            child: IntrinsicHeight(
              child: Row(
                children: [
                  Expanded(
                    child: _Stat(label: 'Kasılma', value: '${records.length}'),
                  ),
                  const VerticalDivider(),
                  Expanded(
                    child: _Stat(
                      label: 'Ort. süre',
                      value: avgDuration == null
                          ? '-'
                          : formatShortDuration(avgDuration),
                    ),
                  ),
                  const VerticalDivider(),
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
          ),
          const SizedBox(height: 24),
          Center(
            child: BigCircleButton(
              key: const Key('contraction-live'),
              label: running ? 'Kasılma bitti' : 'Kasılma başladı',
              timeText: running ? formatShortDuration(live) : null,
              running: running,
              onPressed: _toggle,
            ),
          ),
          const SizedBox(height: 28),
          if (running || records.isNotEmpty) ...[
            const Eyebrow('Kasılmalar'),
            const SizedBox(height: 12),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  if (running)
                    row(
                      title: 'Kasılma sürüyor',
                      subtitle: formatShortDuration(live),
                      live: true,
                    ),
                  for (var i = records.length - 1; i >= 0; i--) ...[
                    if (running || i < records.length - 1) const Divider(),
                    row(
                      title:
                          '${i + 1}. kasılma · '
                          '${formatShortDuration(records[i].duration)}',
                      subtitle: _intervalText(_state.intervalBefore(i)),
                      live: false,
                    ),
                  ],
                ],
              ),
            ),
            if (records.isNotEmpty) ...[
              const SizedBox(height: 12),
              AppButton(
                label: 'Sıfırla',
                variant: AppButtonVariant.secondary,
                onPressed: _reset,
              ),
            ],
            const SizedBox(height: 16),
          ],
          const DisclaimerText(ContractionTimerView.note),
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
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: theme.textTheme.bodySmall),
          const SizedBox(height: 4),
          Text(
            value,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontSize: 28,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
