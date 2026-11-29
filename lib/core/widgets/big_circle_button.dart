import 'package:flutter/material.dart';
import 'package:yanibasi_app/app/theme.dart';

/// Sayaç ekranlarının büyük yuvarlak düğmesi (kasılma, tekme).
/// `running` iken koyu zemin ve kil halka 1,6 sn'lik nabız atar;
/// "hareketi azalt" açıksa sabit. Basınca 0.94 ölçek.
class BigCircleButton extends StatefulWidget {
  const BigCircleButton({
    super.key,
    required this.label,
    this.sublabel,
    this.timeText,
    this.running = false,
    this.size = 188,
    this.onPressed,
  });

  final String label;
  final String? sublabel;
  final String? timeText;
  final bool running;
  final double size;
  final VoidCallback? onPressed;

  @override
  State<BigCircleButton> createState() => _BigCircleButtonState();
}

class _BigCircleButtonState extends State<BigCircleButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );
  bool _pressed = false;

  void _syncPulse() {
    final animate = widget.running && !MediaQuery.disableAnimationsOf(context);
    if (animate && !_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    } else if (!animate && _pulse.isAnimating) {
      _pulse.stop();
      _pulse.value = 0;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncPulse();
  }

  @override
  void didUpdateWidget(BigCircleButton old) {
    super.didUpdateWidget(old);
    _syncPulse();
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final outer = widget.size + 24 + 3;
    return Semantics(
      button: true,
      label: [
        widget.label,
        if (widget.timeText != null) widget.timeText!,
        if (widget.sublabel != null) widget.sublabel!,
      ].join(', '),
      excludeSemantics: true,
      onTap: widget.onPressed,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: widget.onPressed,
        child: SizedBox(
          width: outer,
          height: outer,
          child: Stack(
            alignment: Alignment.center,
            children: [
              AnimatedBuilder(
                animation: _pulse,
                builder: (context, _) {
                  final t = widget.running ? _pulse.value : 0.0;
                  return Opacity(
                    opacity: widget.running ? 1 - 0.5 * t : 1,
                    child: Transform.scale(
                      scale: 1 + 0.04 * t,
                      child: Container(
                        width: outer,
                        height: outer,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: widget.running
                                ? AppColors.clay
                                : AppColors.stone,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
              AnimatedScale(
                scale: _pressed ? 0.94 : 1,
                duration: const Duration(milliseconds: 100),
                child: Container(
                  width: widget.size,
                  height: widget.size,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: widget.running ? AppColors.deep : AppColors.primary,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (widget.timeText != null)
                        Text(
                          widget.timeText!,
                          style: theme.displayMedium?.copyWith(
                            color: AppColors.white,
                            fontSize: 40,
                          ),
                        ),
                      Text(
                        widget.label,
                        textAlign: TextAlign.center,
                        style: theme.titleLarge?.copyWith(
                          color: AppColors.white,
                        ),
                      ),
                      if (widget.sublabel != null)
                        Text(
                          widget.sublabel!,
                          textAlign: TextAlign.center,
                          style: theme.bodySmall?.copyWith(
                            color: AppColors.white.withValues(alpha: 0.8),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
