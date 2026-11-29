import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:yanibasi_app/app/theme.dart';

const _tickCount = 40;

/// 40 çentiğin rengi. `weeks` tamamlanan hafta.
/// `i < weeks - 1` geçmiş (çam), `i == weeks - 1` bu hafta (kil), kalanı silik.
/// `weeks <= 0` hepsi silik; `weeks > 40` hepsi çam.
List<Color> tickColors(int weeks) {
  final faint = AppColors.deep.withValues(alpha: 0.16);
  return [
    for (var i = 0; i < _tickCount; i++)
      if (weeks > _tickCount)
        AppColors.primary
      else if (i < weeks - 1)
        AppColors.primary
      else if (i == weeks - 1)
        AppColors.clay
      else
        faint,
  ];
}

/// Gebelik haftası halkası: 40 çentik, saat 12'den saat yönünde (9° adım).
/// `child` ortada gösterilir (genelde hafta sayısı).
class WeekRing extends StatelessWidget {
  const WeekRing({super.key, required this.weeks, this.size = 228, this.child});

  final int weeks;
  final double size;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '40 haftanın $weeks. haftası',
      excludeSemantics: true,
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            CustomPaint(
              size: Size.square(size),
              painter: _WeekRingPainter(weeks),
            ),
            if (child != null)
              MediaQuery.withClampedTextScaling(
                maxScaleFactor: 1.15,
                child: child!,
              ),
          ],
        ),
      ),
    );
  }
}

class _WeekRingPainter extends CustomPainter {
  _WeekRingPainter(this.weeks);

  final int weeks;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final outer = size.width / 2 - 4;
    final colors = tickColors(weeks);
    for (var i = 0; i < _tickCount; i++) {
      final current = weeks >= 1 && weeks <= _tickCount && i == weeks - 1;
      final length = current ? 22.0 : 14.0;
      final paint = Paint()
        ..color = colors[i]
        ..strokeWidth = current ? 7 : 3
        ..strokeCap = StrokeCap.round;
      final angle = -math.pi / 2 + i * (2 * math.pi / _tickCount);
      final dir = Offset(math.cos(angle), math.sin(angle));
      canvas.drawLine(
        center + dir * outer,
        center + dir * (outer - length),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_WeekRingPainter old) => old.weeks != weeks;
}
