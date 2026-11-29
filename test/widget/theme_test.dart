import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/app/theme.dart';

void main() {
  test('başlıklar mürekkep (deep), gövde metinleri ink renginde (okunur)', () {
    final t = buildAppTheme().textTheme;
    for (final style in [
      t.headlineMedium,
      t.headlineSmall,
      t.titleLarge,
      t.titleMedium,
    ]) {
      expect(style!.color, AppColors.deep);
    }
    for (final style in [t.bodyLarge, t.bodyMedium]) {
      expect(style!.color, AppColors.ink);
    }
    // Karar notu (YT1): yardımcı metin `muted` (plan §4.3).
    expect(t.bodySmall!.color, AppColors.muted);
  });

  test('yeni tasarım temeli: zemin, sekme göstergesi, yazı tipleri', () {
    final theme = buildAppTheme();
    expect(theme.scaffoldBackgroundColor, AppColors.canvas);
    expect(theme.colorScheme.secondaryContainer, AppColors.seafoam);
    expect(theme.colorScheme.surfaceTint, Colors.transparent);
    expect(theme.textTheme.headlineMedium!.fontFamily, 'Fraunces');
    expect(theme.textTheme.bodyMedium!.fontFamily, 'DMSans');
    expect(theme.textTheme.bodyMedium!.fontSize, 16);
  });

  testWidgets('Türkçe karakterler iki yazı tipinde de çizilir', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Builder(
          builder: (context) {
            final t = Theme.of(context).textTheme;
            return Column(
              children: [
                Text('ĞÜŞİÖÇ ğüşıöç', style: t.headlineMedium),
                Text('ĞÜŞİÖÇ ğüşıöç', style: t.bodyMedium),
              ],
            );
          },
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('ĞÜŞİÖÇ ğüşıöç'), findsNWidgets(2));
  });
}
