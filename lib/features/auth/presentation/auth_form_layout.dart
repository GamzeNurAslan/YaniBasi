import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/bottom_action_bar.dart';
import '../../../core/widgets/brand_mark.dart';
import '../../../core/widgets/step_progress.dart';

/// Hesap adımı etiketleri (kayıt, rıza, başlangıç ekranlarında ortak).
const signUpStepLabels = ['Hesap', 'Rıza', 'Gebelik'];

/// Giriş, kayıt ve şifre sıfırlama görünümlerinin ortak iskeleti.
///
/// - `tagline` verilirse üstte ten rengi marka paneli çıkar; klavye açıkken ya
///   da ekran kısaysa (< 700 dp) panel yerine küçük marka satırı gösterilir.
/// - `stepCurrent` verilirse üstte adım çubuğu çıkar.
/// - `bottomBar` verilirse ana buton sabit alt çubukta durur.
class AuthFormLayout extends StatelessWidget {
  const AuthFormLayout({
    super.key,
    required this.title,
    required this.children,
    this.errorMessage,
    this.infoMessage,
    this.tagline,
    this.subtitle,
    this.stepCurrent,
    this.bottomBar,
  });

  final String title;
  final List<Widget> children;
  final String? errorMessage;
  final String? infoMessage;
  final String? tagline;
  final String? subtitle;
  final int? stepCurrent;
  final Widget? bottomBar;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Scaffold klavye boşluğunu (`viewInsets`) tükettiği için klavye gövde
    // yüksekliğini küçültür; kısa gövde = klavye açık ya da kısa ekran.
    return LayoutBuilder(
      builder: (context, constraints) =>
          _build(context, theme, constraints.maxHeight < 700),
    );
  }

  Widget _build(BuildContext context, ThemeData theme, bool compact) {
    final scroll = SafeArea(
      bottom: bottomBar == null,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (stepCurrent != null) ...[
              StepProgress(current: stepCurrent!, labels: signUpStepLabels),
              const SizedBox(height: 24),
            ] else if (tagline != null && !compact)
              _BrandPanel(tagline: tagline!)
            else
              const _BrandRow(),
            const SizedBox(height: 24),
            Text(title, style: theme.textTheme.headlineMedium),
            if (subtitle != null) ...[
              const SizedBox(height: 8),
              Text(subtitle!, style: theme.textTheme.bodyLarge),
            ],
            const SizedBox(height: 24),
            if (infoMessage != null) ...[
              Text(infoMessage!),
              const SizedBox(height: 16),
            ],
            ...children,
            if (errorMessage != null) ...[
              const SizedBox(height: 16),
              Semantics(
                liveRegion: true,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.error_outline, color: theme.colorScheme.error),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        errorMessage!,
                        style: TextStyle(color: theme.colorScheme.error),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
    if (bottomBar == null) return scroll;
    return Column(
      children: [
        Expanded(child: scroll),
        BottomActionBar(child: bottomBar!),
      ],
    );
  }
}

class _BrandRow extends StatelessWidget {
  const _BrandRow();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const BrandMark(size: 28, background: AppColors.canvas),
        const SizedBox(width: 8),
        Text('Yanıbaşı', style: Theme.of(context).textTheme.headlineSmall),
      ],
    );
  }
}

/// Ten rengi marka paneli (212 yükseklik, köşe 28). Düz şekiller, degrade yok.
class _BrandPanel extends StatelessWidget {
  const _BrandPanel({required this.tagline});

  final String tagline;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: Container(
        height: 212,
        color: AppColors.peach,
        child: Stack(
          children: [
            Positioned.fill(child: CustomPaint(painter: _PanelPainter())),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _PanelBrand(),
                  const Spacer(),
                  SizedBox(
                    width: 160,
                    child: Text(tagline, style: theme.bodyMedium),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PanelBrand extends StatelessWidget {
  const _PanelBrand();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const BrandMark(size: 28, background: AppColors.peach),
        const SizedBox(width: 8),
        Text('Yanıbaşı', style: Theme.of(context).textTheme.headlineSmall),
      ],
    );
  }
}

/// Bebeğin etrafındaki yerin "yakın planı": büyük soluk daire, kesik çizgili
/// halka, çam daire ve kil nokta.
class _PanelPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width - 80, size.height - 60);
    canvas.drawCircle(
      center,
      120,
      Paint()..color = AppColors.white.withValues(alpha: 0.35),
    );
    final ring = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    const dashes = 36;
    for (var i = 0; i < dashes; i++) {
      final start = i * 2 * 3.141592653589793 / dashes;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: 62),
        start,
        2 * 3.141592653589793 / dashes / 2,
        false,
        ring,
      );
    }
    canvas.drawCircle(center, 31, Paint()..color = AppColors.primary);
    canvas.drawCircle(
      center + const Offset(44, -50),
      11,
      Paint()..color = AppColors.clay,
    );
  }

  @override
  bool shouldRepaint(_PanelPainter old) => false;
}
