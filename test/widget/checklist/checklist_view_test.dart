import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/app/theme.dart';
import 'package:yanibasi_app/features/checklist/domain/checklist.dart';
import 'package:yanibasi_app/features/checklist/presentation/checklist_view.dart';

ChecklistEntry e(String key, String title, String group, {bool done = false}) =>
    ChecklistEntry(key: key, title: title, group: group, isDone: done);

final entries = [
  e('kimlik', 'Kimlik kartı', 'belgeler', done: true),
  e('sabahlik', 'Sabahlık', 'anne'),
  e('battaniye', 'Battaniye', 'bebek'),
];
const groups = {
  'anne': 'Senin için',
  'bebek': 'Bebek için',
  'belgeler': 'Belgeler',
};

Widget host(
  Future<void> Function(String, bool) onToggle, {
  List<ChecklistEntry>? list,
}) => MaterialApp(
  theme: buildAppTheme(),
  home: MediaQuery(
    data: const MediaQueryData(
      size: Size(360, 800),
      textScaler: TextScaler.linear(1.3),
    ),
    child: Scaffold(
      body: ChecklistView(
        entries: list ?? entries,
        groupTitles: groups,
        onToggle: onToggle,
      ),
    ),
  ),
);

void main() {
  setUp(() {});

  Future<void> bigScreen(WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  testWidgets('grup başlıkları ve ilerleme görünür', (tester) async {
    await bigScreen(tester);
    await tester.pumpWidget(host((_, _) async {}));
    expect(find.text('Senin için'), findsOneWidget);
    expect(find.text('Bebek için'), findsOneWidget);
    expect(find.text('Belgeler'), findsOneWidget);
    expect(find.text('1/3 hazır'), findsOneWidget);
    expect(
      tester
          .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
          .value,
      closeTo(1 / 3, 0.001),
    );
  });

  testWidgets('işaretleme hemen görünür, onToggle bitmeden', (tester) async {
    await bigScreen(tester);
    final gate = Completer<void>();
    final calls = <(String, bool)>[];
    await tester.pumpWidget(
      host((k, v) {
        calls.add((k, v));
        return gate.future;
      }),
    );
    await tester.tap(find.text('Sabahlık'));
    await tester.pump();
    expect(find.text('2/3 hazır'), findsOneWidget);
    expect(calls, [('sabahlik', true)]);
    gate.complete();
    await tester.pump();
    expect(find.text('2/3 hazır'), findsOneWidget);
  });

  testWidgets('işareti kaldırmak onToggle(key, false) çağırır', (tester) async {
    await bigScreen(tester);
    final calls = <(String, bool)>[];
    await tester.pumpWidget(host((k, v) async => calls.add((k, v))));
    await tester.tap(find.text('Kimlik kartı'));
    await tester.pump();
    expect(calls, [('kimlik', false)]);
    expect(find.text('0/3 hazır'), findsOneWidget);
  });

  testWidgets('hata olunca işaret geri alınır ve mesaj görünür', (
    tester,
  ) async {
    await bigScreen(tester);
    await tester.pumpWidget(host((_, _) async => throw Exception('x')));
    await tester.tap(find.text('Sabahlık'));
    await tester.pump();
    await tester.pump();
    expect(find.text('1/3 hazır'), findsOneWidget);
    expect(find.text('Kaydedilemedi, tekrar dene.'), findsOneWidget);
    expect(
      tester
          .widget<CheckboxListTile>(
            find.widgetWithText(CheckboxListTile, 'Sabahlık'),
          )
          .value,
      isFalse,
    );
  });

  testWidgets('bekleyen madde için ikinci dokunma yok sayılır', (tester) async {
    await bigScreen(tester);
    final gate = Completer<void>();
    var calls = 0;
    await tester.pumpWidget(
      host((_, _) {
        calls++;
        return gate.future;
      }),
    );
    await tester.tap(find.text('Sabahlık'));
    await tester.pump();
    await tester.tap(find.text('Sabahlık'));
    await tester.pump();
    expect(calls, 1);
    gate.complete();
    await tester.pump();
  });

  testWidgets('grubu olmayan madde Diğer altında görünür', (tester) async {
    await bigScreen(tester);
    await tester.pumpWidget(
      host((_, _) async {}, list: [e('x', 'Tuhaf madde', 'bilinmeyen')]),
    );
    expect(find.text('Diğer'), findsOneWidget);
    expect(find.text('Tuhaf madde'), findsOneWidget);
  });

  testWidgets('1.3 yazı ölçeğinde taşma yok', (tester) async {
    await tester.pumpWidget(host((_, _) async {}));
    expect(tester.takeException(), isNull);
  });
}
