import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/app_button.dart';
import '../domain/breathing_pattern.dart';

/// Yönlendirmeli nefes egzersizi: 4 sn al, 4 sn tut, 6 sn ver. Daire nefese
/// göre büyür ve küçülür. Tıbbi bir iddiası yoktur.
///
/// Yeni tasarım (PNG 32): çam zemin üstünde kesikli halka, içinde ten rengi
/// daire; evre adı ve geri sayım; altta evre uzunluklarıyla orantılı üç
/// çubuk. "Hareketi azalt" açıksa daire sabit kalır, yazı ve çubuklar ilerler.
class BreathingView extends StatefulWidget {
  const BreathingView({super.key});

  static const note =
      'Rahatlamana yardımcı olması için basit bir nefes egzersizi. Kendini iyi '
      'hissetmiyorsan egzersizi bırak ve doktorunla konuş.';

  @override
  State<BreathingView> createState() => _BreathingViewState();
}

class _BreathingViewState extends State<BreathingView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: BreathingPattern.cycle,
  );
  bool _running = false;

  static const _phases = [
    (BreathingPhase.inhale, BreathingPattern.inhale, 'Al'),
    (BreathingPhase.hold, BreathingPattern.hold, 'Tut'),
    (BreathingPhase.exhale, BreathingPattern.exhale, 'Ver'),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() {
      _running = !_running;
      if (_running) {
        _controller.repeat();
      } else {
        _controller
          ..stop()
          ..value = 0;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final still = MediaQuery.disableAnimationsOf(context);
    const onDark = AppColors.white;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final elapsed = BreathingPattern.cycle * _controller.value;
            final phase = BreathingPattern.phaseAt(elapsed);
            final ms = elapsed.inMilliseconds;
            final scale = !_running || still
                ? 0.0
                : BreathingPattern.scaleAt(elapsed);
            // 0.56 ↔ 1.0 (PNG 32 notu).
            final factor = 0.56 + 0.44 * scale;

            var start = 0;
            final progress = <double>[];
            var remaining = 0;
            for (final (p, d, _) in _phases) {
              final len = d.inMilliseconds;
              final within = (ms - start).clamp(0, len);
              progress.add(_running ? within / len : 0);
              if (_running && p == phase) {
                remaining = ((len - within) / 1000).ceil();
              }
              start += len;
            }

            return Column(
              children: [
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, box) {
                      final ring = math.min(
                        math.min(box.maxWidth, box.maxHeight),
                        300.0,
                      );
                      final circle = ring * 0.62 * factor;
                      return Center(
                        child: CustomPaint(
                          painter: _DashedRing(
                            color: onDark.withValues(alpha: 0.5),
                          ),
                          child: SizedBox(
                            width: ring,
                            height: ring,
                            child: Center(
                              child: Container(
                                key: const Key('breathing-circle'),
                                width: circle,
                                height: circle,
                                decoration: const BoxDecoration(
                                  color: AppColors.peach,
                                  shape: BoxShape.circle,
                                ),
                                alignment: Alignment.center,
                                child: MediaQuery.withClampedTextScaling(
                                  maxScaleFactor: 1.15,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        _running ? phase.label : 'Hazır',
                                        textAlign: TextAlign.center,
                                        style: theme.textTheme.headlineSmall
                                            ?.copyWith(fontSize: 28),
                                      ),
                                      if (_running)
                                        Text(
                                          '$remaining',
                                          style: theme.textTheme.titleLarge
                                              ?.copyWith(
                                                color: AppColors.muted,
                                                fontFeatures: const [
                                                  FontFeature.tabularFigures(),
                                                ],
                                              ),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Row(
                  children: [
                    for (final (i, (_, d, short)) in _phases.indexed) ...[
                      if (i > 0) const SizedBox(width: 8),
                      Expanded(
                        flex: d.inSeconds,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            LinearProgressIndicator(
                              value: progress[i],
                              minHeight: 4,
                              borderRadius: BorderRadius.circular(999),
                              color: onDark,
                              backgroundColor: onDark.withValues(alpha: 0.2),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '$short · ${d.inSeconds}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: onDark,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: AppButton(
                    label: _running ? 'Durdur' : 'Başla',
                    icon: _running ? Icons.pause : Icons.play_arrow_outlined,
                    variant: AppButtonVariant.secondary,
                    onPressed: _toggle,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  BreathingView.note,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: onDark.withValues(alpha: 0.85),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Kesikli ince halka.
class _DashedRing extends CustomPainter {
  const _DashedRing({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final radius = size.shortestSide / 2 - 1;
    final center = size.center(Offset.zero);
    const dashes = 72;
    const sweep = 2 * math.pi / dashes;
    for (var i = 0; i < dashes; i++) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        i * sweep,
        sweep * 0.5,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_DashedRing old) => old.color != color;
}
