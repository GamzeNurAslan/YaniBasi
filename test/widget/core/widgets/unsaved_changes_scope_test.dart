import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/core/widgets/unsaved_changes_scope.dart';

/// İlk sayfadan "Form"a gidilir; form sayfası [hasChanges] ile sarılır.
Future<void> pumpPushed(WidgetTester tester, {required bool hasChanges}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => UnsavedChangesScope(
                  hasChanges: hasChanges,
                  child: Scaffold(
                    appBar: AppBar(title: const Text('Form')),
                    body: const SizedBox(),
                  ),
                ),
              ),
            ),
            child: const Text('Aç'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Aç'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('değişiklik yoksa geri tuşu doğrudan döner', (tester) async {
    await pumpPushed(tester, hasChanges: false);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    expect(find.text('Değişiklikler kaydedilmesin mi?'), findsNothing);
    expect(find.text('Aç'), findsOneWidget);
  });

  testWidgets('değişiklik varken onay sorulur; Vazgeç formda bırakır', (
    tester,
  ) async {
    await pumpPushed(tester, hasChanges: true);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Değişiklikler kaydedilmesin mi?'), findsOneWidget);
    expect(find.text('Yaptığın değişiklikler kaybolacak.'), findsOneWidget);

    await tester.tap(find.text('Vazgeç'));
    await tester.pumpAndSettle();
    expect(find.text('Form'), findsOneWidget);
  });

  testWidgets('"Kaydetmeden çık" önceki ekrana döner', (tester) async {
    await pumpPushed(tester, hasChanges: true);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kaydetmeden çık'));
    await tester.pumpAndSettle();

    expect(find.text('Form'), findsNothing);
    expect(find.text('Aç'), findsOneWidget);
  });

  testWidgets('geri dönülecek ekran yoksa karışmaz', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: UnsavedChangesScope(hasChanges: true, child: Text('İlk')),
      ),
    );
    final scope = tester.widget<PopScope<Object?>>(
      find.byWidgetPredicate((w) => w is PopScope),
    );
    expect(scope.canPop, isTrue);
  });
}
