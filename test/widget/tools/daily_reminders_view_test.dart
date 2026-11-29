import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/app/theme.dart';
import 'package:yanibasi_app/features/tools/domain/daily_reminders.dart';
import 'package:yanibasi_app/features/tools/presentation/daily_reminders_section.dart';
import 'package:yanibasi_app/features/tools/presentation/water_view.dart';

/// YT10: su kartındaki hatırlatma satırları, vitamin kartı, sessiz saatler.
Widget host(Widget child) => MaterialApp(
  theme: buildAppTheme(),
  home: Scaffold(body: child),
);

void main() {
  final now = DateTime(2026, 11, 30, 10, 15);
  final today = DateTime(2026, 11, 30);

  Future<void> big(WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  Widget water(
    DailyReminderSettings s,
    List<DailyReminderSettings> changes, {
    VitaminLog log = const VitaminLog(),
    VoidCallback? onToggle,
  }) => WaterView(
    count: 2,
    goal: 8,
    onAdd: (_) {},
    onGoalChanged: (_) {},
    waterReminder: WaterReminderRows(
      settings: s,
      now: now,
      onChanged: changes.add,
    ),
    extra: [
      VitaminCard(
        settings: s,
        log: log,
        today: today,
        onChanged: changes.add,
        onToggleToday: onToggle ?? () {},
      ),
      QuietHoursRow(settings: s, onChanged: changes.add),
    ],
  );

  testWidgets('kapalıyken satırlar yok; anahtar açınca ayar değişir', (
    tester,
  ) async {
    await big(tester);
    final changes = <DailyReminderSettings>[];
    await tester.pumpWidget(
      host(water(const DailyReminderSettings(), changes)),
    );
    expect(find.text('Hatırlat'), findsNothing);
    await tester.tap(find.text('Su hatırlatması'));
    expect(changes.single.waterOn, isTrue);
    expect(changes.single.vitaminOn, isFalse);
  });

  testWidgets('açıkken aralık ve sonraki saat görünür', (tester) async {
    await big(tester);
    await tester.pumpWidget(
      host(water(const DailyReminderSettings(waterOn: true), [])),
    );
    expect(find.text('09:00–21:00 · 2 saatte bir'), findsOneWidget);
    expect(find.text('11:00'), findsOneWidget);
    expect(find.text('22:00 – 08:00 arası bildirim yok'), findsOneWidget);
  });

  testWidgets('vitamin: "Bugün aldım", şeritte alınmayan gün "–"', (
    tester,
  ) async {
    await big(tester);
    var toggled = 0;
    await tester.pumpWidget(
      host(
        water(
          const DailyReminderSettings(vitaminOn: true),
          [],
          log: const VitaminLog({'2026-11-29'}),
          onToggle: () => toggled++,
        ),
      ),
    );
    expect(find.text('Her gün 09:00'), findsOneWidget);
    expect(find.bySemanticsLabel('Pt, alınmadı'), findsOneWidget);
    expect(find.bySemanticsLabel('Pz, alındı'), findsOneWidget);
    expect(find.text('–'), findsNWidgets(6));
    await tester.tap(find.text('Bugün aldım'));
    expect(toggled, 1);
  });

  testWidgets('vitamin bugün alındıysa düğme "Alındı"', (tester) async {
    await big(tester);
    await tester.pumpWidget(
      host(
        water(
          const DailyReminderSettings(),
          [],
          log: const VitaminLog({'2026-11-30'}),
        ),
      ),
    );
    expect(find.text('Alındı'), findsOneWidget);
    expect(find.text('Bugün aldım'), findsNothing);
  });

  testWidgets('aralık alt sayfası: 3 saatte bir seçilir', (tester) async {
    await big(tester);
    final changes = <DailyReminderSettings>[];
    await tester.pumpWidget(
      host(water(const DailyReminderSettings(waterOn: true), changes)),
    );
    await tester.tap(find.text('Hatırlat'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('3 saatte bir'));
    await tester.pump();
    await tester.tap(find.text('Tamam'));
    await tester.pumpAndSettle();
    expect(changes.single.waterIntervalHours, 3);
  });
}
