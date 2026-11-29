import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Başlangıç formundaki gömülü takvimde (`CalendarDatePicker`) ayın bir gününe
/// dokunur. Gün numarası yalnızca gösterilen ayın günlerinde aranır.
Future<void> pickCalendarDay(WidgetTester tester, int day) async {
  final cell = find.descendant(
    of: find.byType(CalendarDatePicker),
    matching: find.text('$day'),
  );
  await tester.ensureVisible(cell);
  await tester.pumpAndSettle();
  await tester.tap(cell);
  await tester.pumpAndSettle();
}
