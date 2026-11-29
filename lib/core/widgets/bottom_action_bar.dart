import 'package:flutter/material.dart';
import 'package:yanibasi_app/app/theme.dart';

/// Form ekranlarında sabit alt buton çubuğu. Kullanım: `Column` içinde
/// `Expanded(kaydırılan içerik)` + `BottomActionBar(child: …)`.
class BottomActionBar extends StatelessWidget {
  const BottomActionBar({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.canvas,
        border: Border(top: BorderSide(color: AppColors.stone)),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          12,
          20,
          8 + MediaQuery.paddingOf(context).bottom,
        ),
        child: child,
      ),
    );
  }
}
