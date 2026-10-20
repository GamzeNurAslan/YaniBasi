import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/app/theme.dart';

void main() {
  test('başlık ve gövde metinleri ink renginde (okunur)', () {
    final t = buildAppTheme().textTheme;
    for (final style in [
      t.headlineSmall,
      t.titleMedium,
      t.bodyLarge,
      t.bodyMedium,
      t.bodySmall,
    ]) {
      expect(style!.color, AppColors.ink);
    }
  });
}
