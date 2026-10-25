import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/app/theme.dart';
import 'package:yanibasi_app/core/widgets/empty_state.dart';
import 'package:yanibasi_app/core/widgets/error_state.dart';

Widget host(Widget w) => MaterialApp(
  theme: buildAppTheme(),
  home: Scaffold(body: w),
);

void main() {
  testWidgets('EmptyState mesaj ve eylem', (tester) async {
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

  testWidgets('ErrorState Tekrar dene', (tester) async {
    var n = 0;
    await tester.pumpWidget(
      host(ErrorState(message: 'Bir sorun oldu.', onRetry: () => n++)),
    );
    await tester.tap(find.text('Tekrar dene'));
    expect(n, 1);
  });
}
