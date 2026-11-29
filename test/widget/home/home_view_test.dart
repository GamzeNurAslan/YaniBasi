import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/app/theme.dart';
import 'package:yanibasi_app/features/home/presentation/home_view.dart';

Widget host(HomeView view) {
  return MaterialApp(
    theme: buildAppTheme(),
    home: MediaQuery(
      data: const MediaQueryData(
        size: Size(360, 640),
        textScaler: TextScaler.linear(1.3),
      ),
      child: Scaffold(body: view),
    ),
  );
}

void main() {
  testWidgets('ad varsa Merhaba, ad', (tester) async {
    await tester.pumpWidget(host(const HomeView(displayName: 'Ayşe')));
    expect(find.text('Merhaba, Ayşe'), findsOneWidget);
  });

  testWidgets('ad yoksa yalnızca Merhaba', (tester) async {
    await tester.pumpWidget(host(const HomeView()));
    expect(find.text('Merhaba'), findsOneWidget);
  });

  testWidgets('null bölümler gösterilmez, verilenler gösterilir', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(const HomeView(pregnancySection: Text('Gebelik bölümü'))),
    );
    expect(find.text('Gebelik bölümü'), findsOneWidget);
    expect(find.text('Randevu bölümü'), findsNothing);
  });

  testWidgets('araçlar bölümü verilince gösterilir (M7.9)', (tester) async {
    await tester.pumpWidget(
      host(const HomeView(toolsSection: Text('Araçlar bölümü'))),
    );
    expect(find.text('Araçlar bölümü'), findsOneWidget);
  });

  testWidgets('tehlike işaretleri kartı dokununca callback çağırır', (
    tester,
  ) async {
    var opened = false;
    await tester.pumpWidget(
      host(HomeView(onOpenDangerSigns: () => opened = true)),
    );
    await tester.tap(find.text('Ne zaman hemen yardım almalısın?'));
    expect(opened, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('acil arama alanı tehlike kartının altında gösterilir (M7.5)', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        const HomeView(
          onOpenDangerSigns: null,
          emergencyAction: Text('Acil arama alanı'),
        ),
      ),
    );
    final action = find.text('Acil arama alanı');
    await tester.scrollUntilVisible(
      action,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(action, findsOneWidget);
    final card = find.text('Ne zaman hemen yardım almalısın?');
    expect(
      tester.getTopLeft(action).dy,
      greaterThan(tester.getTopLeft(card).dy),
    );
  });
}
