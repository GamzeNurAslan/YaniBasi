import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/features/content/data/weekly_content_source.dart';
import 'package:yanibasi_app/features/content/domain/weekly_content.dart';

import '../../helpers/pump_app.dart';
import 'week_detail_screen_test.dart' show FakeWeeklyContentSource;

void main() {
  final source = FakeWeeklyContentSource(
    const WeeklyContentFile(
      schemaVersion: 1,
      contentVersion: '2026-10-26',
      sources: [],
      weeks: [],
    ),
  );

  for (final path in ['/ana-sayfa/hafta/12', '/ana-sayfa/hafta/abc']) {
    testWidgets('$path çökmeden hazırlanıyor gösterir', (tester) async {
      await tester.pumpRouterApp(
        initialLocation: path,
        overrides: [weeklyContentSourceProvider.overrideWithValue(source)],
      );
      await tester.pumpAndSettle();
      expect(find.text('Bu hafta için içerik hazırlanıyor.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
