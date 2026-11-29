import 'package:flutter/material.dart';
import 'package:yanibasi_app/app/theme.dart';

/// Yanıbaşı işareti: büyük daire (anne) ve yanında küçük daire (bebek),
/// aralarında zemin renginde ince kenar. Düz şekiller, degrade yok.
///
/// `background`: işaretin üstünde durduğu zemin (kenar rengi). `onDark` ise
/// büyük daire ten, küçük daire kil olur (açılış ekranı).
class BrandMark extends StatelessWidget {
  const BrandMark({
    super.key,
    this.size = 28,
    this.onDark = false,
    this.background,
  });

  final double size;
  final bool onDark;
  final Color? background;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Yanıbaşı işareti',
      excludeSemantics: true,
      child: CustomPaint(
        size: Size.square(size),
        painter: _BrandMarkPainter(
          big: onDark ? AppColors.peach : AppColors.primary,
          small: AppColors.clay,
          edge: background ?? (onDark ? AppColors.primary : AppColors.peach),
        ),
      ),
    );
  }
}

class _BrandMarkPainter extends CustomPainter {
  const _BrandMarkPainter({
    required this.big,
    required this.small,
    required this.edge,
  });

  final Color big;
  final Color small;
  final Color edge;

  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.width / 56;
    final bigCenter = Offset(24 * unit, 32 * unit);
    final smallCenter = Offset(40 * unit, 20 * unit);
    canvas.drawCircle(bigCenter, 19 * unit, Paint()..color = big);
    canvas.drawCircle(smallCenter, 15 * unit, Paint()..color = edge);
    canvas.drawCircle(smallCenter, 11 * unit, Paint()..color = small);
  }

  @override
  bool shouldRepaint(_BrandMarkPainter old) =>
      old.big != big || old.small != small || old.edge != edge;
}
