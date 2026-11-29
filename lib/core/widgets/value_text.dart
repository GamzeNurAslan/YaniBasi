import 'package:flutter/material.dart';
import 'package:yanibasi_app/app/theme.dart';

const _tabular = [FontFeature.tabularFigures()];

/// Değer + birim ("64,2 kg"). Metni hazırlamak çağıranın işi
/// (`measurement_format.dart`); sağlık değeri renklendirilmez, hep `deep`.
class ValueText extends StatelessWidget {
  const ValueText(this.value, {super.key, this.unit, this.large = false});

  final String value;
  final String? unit;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final valueStyle = large
        ? theme.displaySmall?.copyWith(
            fontSize: 32,
            height: 1.1,
            letterSpacing: 0,
            fontFeatures: _tabular,
          )
        : theme.titleLarge?.copyWith(fontFeatures: _tabular);
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: value, style: valueStyle),
          if (unit != null && unit!.isNotEmpty) ...[
            const TextSpan(text: '  '),
            TextSpan(
              text: unit,
              style: theme.labelSmall?.copyWith(
                color: AppColors.muted,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
