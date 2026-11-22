import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/app/theme.dart';
import 'package:yanibasi_app/features/content/domain/disclaimers.dart';
import 'package:yanibasi_app/features/content/domain/emergency.dart';
import 'package:yanibasi_app/features/content/presentation/danger_signs_screen.dart';
import 'package:yanibasi_app/features/content/presentation/emergency_call_button.dart';

Widget host(Widget child) => MaterialApp(
  theme: buildAppTheme(),
  home: MediaQuery(
    data: const MediaQueryData(
      size: Size(360, 640),
      textScaler: TextScaler.linear(1.3),
    ),
    child: child,
  ),
);

void main() {
  testWidgets('başlık, işaretler, 112 metni ve kaynak görünür', (tester) async {
    await tester.pumpWidget(host(const DangerSignsScreen()));

    expect(find.text(Disclaimers.dangerSignsTitle), findsWidgets);
    await tester.scrollUntilVisible(
      find.text(Disclaimers.emergencyCall),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text(Disclaimers.emergencyCall), findsOneWidget);
    expect(find.textContaining('Doğum Öncesi Bakım'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('bütün tehlike işaretleri listelenir', (tester) async {
    await tester.pumpWidget(host(const DangerSignsScreen()));
    for (final sign in Disclaimers.dangerSigns) {
      await tester.scrollUntilVisible(
        find.textContaining(sign),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.textContaining(sign), findsOneWidget);
    }
  });

  testWidgets('kaynağa dokununca bağlantı açılır', (tester) async {
    Uri? opened;
    await tester.pumpWidget(
      host(DangerSignsScreen(onOpenSource: (uri) => opened = uri)),
    );
    final source = find.textContaining('Doğum Öncesi Bakım');
    await tester.scrollUntilVisible(
      source,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(source);
    expect(opened?.scheme, 'https');
  });

  testWidgets('112 kutusunda acil arama butonu var, tel:112 açar (M7.5)', (
    tester,
  ) async {
    Uri? called;
    await tester.pumpWidget(
      host(
        DangerSignsScreen(
          onCall: (uri) async {
            called = uri;
            return true;
          },
        ),
      ),
    );
    final button = find.text(EmergencyCallButton.label);
    expect(button, findsOneWidget);
    await tester.tap(button);
    await tester.pump();
    expect(called, emergencyCallUri);
    expect(tester.takeException(), isNull);
  });
}
