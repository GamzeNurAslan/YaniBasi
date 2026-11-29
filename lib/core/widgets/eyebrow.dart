import 'package:flutter/material.dart';

/// Türkçe kurallarıyla büyük harf: i→İ, ı→I. (`toUpperCase` 'i'yi 'I' yapar.)
String trUpper(String s) =>
    s.replaceAll('i', 'İ').replaceAll('ı', 'I').toUpperCase();

/// Küçük, büyük harfli, aralıklı etiket ("PAZAR, 29 KASIM").
/// Ekran okuyucu özgün metni okur.
class Eyebrow extends StatelessWidget {
  const Eyebrow(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: text,
      excludeSemantics: true,
      child: Text(
        trUpper(text),
        style: Theme.of(context).textTheme.labelMedium,
      ),
    );
  }
}
