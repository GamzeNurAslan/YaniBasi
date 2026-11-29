import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:yanibasi_app/app/theme.dart';
import 'package:yanibasi_app/features/content/domain/weekly_content.dart';
import 'package:yanibasi_app/features/content/presentation/danger_signs_screen.dart';
import 'package:yanibasi_app/features/content/presentation/week_detail_view.dart';
import 'package:yanibasi_app/features/tools/presentation/tools_screen.dart';

WeekContent content(int week) => WeekContent(
  week: week,
  status: ContentStatus.published,
  title: 'Hafta $week başlığı',
  baby: 'Bebek metni.',
  mother: 'Anne metni.',
  tips: const ['Birinci öneri', 'İkinci öneri'],
  sourceIds: const [],
  writtenBy: 'Test',
);

Widget host(Widget child) => MaterialApp(
  theme: buildAppTheme(),
  home: MediaQuery(
    data: const MediaQueryData(
      size: Size(360, 800),
      textScaler: TextScaler.linear(1.3),
    ),
    child: Scaffold(body: child),
  ),
);

void main() {
  setUpAll(() => initializeDateFormatting('tr_TR'));

  group('hafta detayı', () {
    testWidgets('çipler ve önceki/sonraki düğmeleri hafta seçtirir', (
      tester,
    ) async {
      final selected = <int>[];
      await tester.pumpWidget(
        host(
          WeekDetailView(
            week: 24,
            currentWeek: 24,
            content: content(24),
            sources: const [],
            onOpenSource: (_) {},
            onSelectWeek: selected.add,
          ),
        ),
      );
      expect(find.text('24. hafta'), findsWidgets);
      expect(find.text('2. TRİMESTER · BU HAFTA'), findsOneWidget);
      expect(find.text('Hafta 24 başlığı'), findsOneWidget);

      await tester.tap(find.text('25. hafta'));
      await tester.tap(find.text('23. hafta'));
      expect(selected, [25, 23]);
    });

    testWidgets('4. haftada önceki düğmesi pasif', (tester) async {
      await tester.pumpWidget(
        host(
          WeekDetailView(
            week: 4,
            content: content(4),
            sources: const [],
            onOpenSource: (_) {},
            onSelectWeek: (_) {},
          ),
        ),
      );
      final prev = tester.widget<OutlinedButton>(
        find.widgetWithText(OutlinedButton, '3. hafta'),
      );
      expect(prev.onPressed, isNull);
    });

    testWidgets('onSelectWeek yoksa çip ve düğme yok', (tester) async {
      await tester.pumpWidget(
        host(
          WeekDetailView(
            week: 24,
            content: content(24),
            sources: const [],
            onOpenSource: (_) {},
          ),
        ),
      );
      expect(find.byType(ChoiceChip), findsNothing);
      expect(find.text('25. hafta'), findsNothing);
    });

    testWidgets('öneriler numaralı', (tester) async {
      await tester.pumpWidget(
        host(
          WeekDetailView(
            week: 24,
            content: content(24),
            sources: const [],
            onOpenSource: (_) {},
          ),
        ),
      );
      await tester.scrollUntilVisible(
        find.text('İkinci öneri'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('1'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
    });
  });

  testWidgets('tehlike işaretleri: numaralı liste, yakın kişi alanı', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: const DangerSignsScreen(contactAction: Text('Eşim kişisini ara')),
      ),
    );
    expect(find.text('Eşim kişisini ara'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('01'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('01'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('araçlar: acil alan ve giriş satırları tam rota verir', (
    tester,
  ) async {
    final opened = <String>[];
    await tester.pumpWidget(
      host(
        ToolsView(
          onOpen: opened.add,
          emergencyAction: const Text('Acil alan'),
          infoItems: toolInfoItems,
        ),
      ),
    );
    expect(find.text('Acil alan'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Hastane çantası'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Hastane çantası'));
    expect(opened, ['/ana-sayfa/hazirlik']);
  });
}
