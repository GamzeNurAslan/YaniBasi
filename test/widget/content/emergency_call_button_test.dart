import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/app/theme.dart';
import 'package:yanibasi_app/features/content/domain/emergency.dart';
import 'package:yanibasi_app/features/content/presentation/emergency_call_button.dart';

Widget host(Widget child) => MaterialApp(
  theme: buildAppTheme(),
  home: MediaQuery(
    data: const MediaQueryData(
      size: Size(360, 640),
      textScaler: TextScaler.linear(1.3),
    ),
    child: Scaffold(body: Center(child: child)),
  ),
);

void main() {
  test('acil arama adresi tel:112', () {
    expect(emergencyNumber, '112');
    expect(emergencyCallUri.scheme, 'tel');
    expect(emergencyCallUri.path, '112');
    expect(emergencyCallUri.toString(), 'tel:112');
  });

  testWidgets('buton görünür, 48 dp ve taşma yok', (tester) async {
    await tester.pumpWidget(
      host(EmergencyCallButton(onCall: (_) async => true)),
    );

    expect(find.text(EmergencyCallButton.label), findsOneWidget);
    expect(find.byIcon(Icons.call_outlined), findsOneWidget);
    final size = tester.getSize(find.byType(EmergencyCallButton));
    expect(size.height, greaterThanOrEqualTo(48));
    expect(tester.takeException(), isNull);
  });

  testWidgets('dokununca tel:112 açılır, mesaj çıkmaz', (tester) async {
    Uri? opened;
    await tester.pumpWidget(
      host(
        EmergencyCallButton(
          onCall: (uri) async {
            opened = uri;
            return true;
          },
        ),
      ),
    );

    await tester.tap(find.text(EmergencyCallButton.label));
    await tester.pump();

    expect(opened, emergencyCallUri);
    expect(find.text(EmergencyCallButton.failureMessage), findsNothing);
  });

  testWidgets('arama ekranı açılamazsa mesaj gösterilir', (tester) async {
    await tester.pumpWidget(
      host(EmergencyCallButton(onCall: (_) async => false)),
    );

    await tester.tap(find.text(EmergencyCallButton.label));
    await tester.pump();

    expect(find.text(EmergencyCallButton.failureMessage), findsOneWidget);
  });

  testWidgets('açma hata fırlatırsa çökmez, aynı mesaj çıkar', (tester) async {
    await tester.pumpWidget(
      host(EmergencyCallButton(onCall: (_) async => throw StateError('yok'))),
    );

    await tester.tap(find.text(EmergencyCallButton.label));
    await tester.pump();

    expect(find.text(EmergencyCallButton.failureMessage), findsOneWidget);
    expect(find.textContaining('StateError'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
