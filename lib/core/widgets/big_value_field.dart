import 'package:flutter/material.dart';

import '../../app/theme.dart';

/// Ölçüm değeri için büyük serif rakamlı alan (YT7, PNG 14; Fraunces 48).
///
/// `AppTextField` gibi etiket alanın üstünde ayrı bir `Text`tir; ekran okuyucu
/// alanı `Semantics(label:)` ile adlandırır. Rakam rengi sabit `deep`: sağlık
/// değeri renklendirilmez.
class BigValueField extends StatelessWidget {
  const BigValueField({
    super.key,
    required this.label,
    required this.controller,
    this.validator,
    this.keyboardType = TextInputType.number,
    this.hint,
  });

  final String label;
  final TextEditingController controller;
  final String? Function(String?)? validator;
  final TextInputType keyboardType;
  final String? hint;

  static const valueStyle = TextStyle(
    fontFamily: 'Fraunces',
    fontSize: 48,
    fontWeight: FontWeight.w400,
    height: 1.1,
    color: AppColors.deep,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(
          child: Text(label, style: Theme.of(context).textTheme.titleSmall),
        ),
        const SizedBox(height: 8),
        Semantics(
          label: label,
          child: TextFormField(
            controller: controller,
            validator: validator,
            keyboardType: keyboardType,
            style: valueStyle,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: valueStyle.copyWith(color: AppColors.muted),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
              errorMaxLines: 3,
            ),
          ),
        ),
      ],
    );
  }
}
