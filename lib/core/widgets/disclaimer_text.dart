import 'package:flutter/material.dart';
import 'package:yanibasi_app/app/theme.dart';

/// Sorumluluk notu: küçük ikon + soluk küçük metin.
class DisclaimerText extends StatelessWidget {
  const DisclaimerText(this.text, {super.key, this.icon = Icons.info_outline});

  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: Icon(icon, size: 15, color: AppColors.muted),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(fontSize: 12, height: 17 / 12),
          ),
        ),
      ],
    );
  }
}
