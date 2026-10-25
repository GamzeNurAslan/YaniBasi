import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/app/theme.dart';
import 'package:yanibasi_app/core/widgets/app_text_field.dart';

void main() {
  testWidgets('şifre alanı göster/gizle', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: const Scaffold(
          body: AppTextField(label: 'Şifre', obscureText: true),
        ),
      ),
    );
    EditableText field() =>
        tester.widget<EditableText>(find.byType(EditableText));
    expect(field().obscureText, isTrue);
    await tester.tap(find.byTooltip('Şifreyi göster'));
    await tester.pump();
    expect(field().obscureText, isFalse);
    expect(find.byTooltip('Şifreyi gizle'), findsOneWidget);
  });
}
