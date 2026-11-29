import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/info_banner.dart';
import '../domain/breathing_pattern.dart';

/// Yönlendirmeli nefes egzersizi: 4 sn al, 4 sn tut, 6 sn ver. Daire nefese
/// göre büyür ve küçülür. Tıbbi bir iddiası yoktur.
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

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 16),
          AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final elapsed = BreathingPattern.cycle * _controller.value;
              final scale = _running ? BreathingPattern.scaleAt(elapsed) : 0.0;
              final size = 140 + 100 * scale;
              return SizedBox(
                height: 260,
                child: Center(
                  child: Container(
                    key: const Key('breathing-circle'),
                    width: size,
                    height: size,
                    decoration: const BoxDecoration(
                      color: AppColors.aqua,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      _running
                          ? BreathingPattern.phaseAt(elapsed).label
                          : 'Hazır',
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          AppButton(label: _running ? 'Durdur' : 'Başla', onPressed: _toggle),
          const SizedBox(height: 24),
          const InfoBanner(text: BreathingView.note),
        ],
      ),
    );
  }
}
