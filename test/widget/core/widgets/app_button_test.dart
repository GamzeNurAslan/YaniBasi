import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/app/theme.dart';
import 'package:yanibasi_app/core/widgets/app_button.dart';

Widget host(AppButton b) => MaterialApp(
  theme: buildAppTheme(),
  home: Scaffold(body: Center(child: b)),
);

void main() {
  testWidgets('dokununca çağrılır', (tester) async {
    var n = 0;
    await tester.pumpWidget(
      host(AppButton(label: 'Kaydet', onPressed: () => n++)),
    );
    await tester.tap(find.text('Kaydet'));
    expect(n, 1);
  });

  testWidgets('isLoading iken çağırmaz, gösterge görünür', (tester) async {
    var n = 0;
    await tester.pumpWidget(
      host(AppButton(label: 'Kaydet', onPressed: () => n++, isLoading: true)),
    );
    await tester.tap(find.byType(FilledButton), warnIfMissed: false);
    expect(n, 0);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
