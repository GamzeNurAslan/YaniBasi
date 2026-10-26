import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/app/theme.dart';
import 'package:yanibasi_app/core/widgets/empty_state.dart';

Widget host(Widget w) => MaterialApp(
  theme: buildAppTheme(),
  home: Scaffold(body: w),
);

void main() {
  testWidgets('mesaj ve eylem gösterilir, eylem çağrılır', (tester) async {
    var n = 0;
    await tester.pumpWidget(
      host(
        EmptyState(
          message: 'Henüz ölçüm yok.',
          actionLabel: 'Ekle',
          onAction: () => n++,
        ),
      ),
    );
    expect(find.text('Henüz ölçüm yok.'), findsOneWidget);
    await tester.tap(find.text('Ekle'));
    expect(n, 1);
  });

  testWidgets('eylem verilmezse düğme çizilmez', (tester) async {
    await tester.pumpWidget(host(const EmptyState(message: 'Boş.')));
    expect(find.byType(TextButton), findsNothing);
  });
}
