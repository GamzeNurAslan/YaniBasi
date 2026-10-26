import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/app/theme.dart';
import 'package:yanibasi_app/core/widgets/error_state.dart';

Widget host(Widget w) => MaterialApp(
  theme: buildAppTheme(),
  home: Scaffold(body: w),
);

void main() {
  testWidgets('Tekrar dene onRetry çağırır', (tester) async {
    var n = 0;
    await tester.pumpWidget(
      host(ErrorState(message: 'Bir sorun oldu.', onRetry: () => n++)),
    );
    expect(find.text('Bir sorun oldu.'), findsOneWidget);
    await tester.tap(find.text('Tekrar dene'));
    expect(n, 1);
  });

  testWidgets('onRetry yoksa Tekrar dene görünmez', (tester) async {
    await tester.pumpWidget(host(const ErrorState(message: 'Bir sorun oldu.')));
    expect(find.text('Tekrar dene'), findsNothing);
  });
}
