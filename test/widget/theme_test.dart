import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/app/theme.dart';

void main() {
  test(
    'başlıklar koyu petrol (deep), gövde metinleri ink renginde (okunur)',
    () {
      final t = buildAppTheme().textTheme;
      for (final style in [
        t.headlineMedium,
        t.headlineSmall,
        t.titleLarge,
        t.titleMedium,
      ]) {
        expect(style!.color, AppColors.deep);
      }
      for (final style in [t.bodyLarge, t.bodyMedium, t.bodySmall]) {
        expect(style!.color, AppColors.ink);
      }
    },
  );
}
