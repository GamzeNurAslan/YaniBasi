import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:yanibasi_app/app/theme.dart';
import 'package:yanibasi_app/features/content/domain/disclaimers.dart';
import 'package:yanibasi_app/features/content/domain/weekly_content.dart';
import 'package:yanibasi_app/features/content/presentation/week_detail_view.dart';

final source = ContentSource(
  id: 'k1',
  title: 'Örnek Rehber',
  publisher: 'Örnek Kurum',
  url: 'https://example.com/rehber',
  accessedOn: DateTime(2026, 10, 17),
);

WeekContent week({ContentStatus status = ContentStatus.published}) =>
    WeekContent(
      week: 12,
      status: status,
      title: 'On ikinci hafta',
      baby: 'Bebek metni.',
      mother: 'Anne metni.',
      tips: const ['Birinci öneri', 'İkinci öneri'],
      sourceIds: const ['k1'],
      writtenBy: 'Yazar',
      reviewedBy: 'Gözden geçiren',
      reviewedOn: DateTime(2026, 11, 5),
    );

Widget host(WeekDetailView view) {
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

const preparing = 'Bu hafta için içerik hazırlanıyor.';

void main() {
  setUpAll(() => initializeDateFormatting('tr_TR'));

  testWidgets('yayımlanmış hafta tüm bölümleri gösterir', (tester) async {
    await tester.pumpWidget(
      host(
        WeekDetailView(
          week: 12,
          content: week(),
          sources: [source],
          onOpenSource: (_) {},
        ),
      ),
    );
    expect(find.text('On ikinci hafta'), findsOneWidget);
    expect(find.text('Bebeğin'), findsOneWidget);
    expect(find.text('Bebek metni.'), findsOneWidget);
    expect(find.text('Sen'), findsOneWidget);
    expect(find.text('Anne metni.'), findsOneWidget);
    expect(find.text('Öneriler'), findsOneWidget);
    expect(find.textContaining('Birinci öneri'), findsOneWidget);
    expect(find.text('Örnek Rehber'), findsOneWidget);
    expect(find.text('Son gözden geçirme: 5 Kasım 2026'), findsOneWidget);
    expect(find.text(preparing), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('sorumluluk metinleri görünür', (tester) async {
    await tester.pumpWidget(
      host(
        WeekDetailView(
          week: 12,
          content: week(),
          sources: [source],
          onOpenSource: (_) {},
        ),
      ),
    );
    await tester.scrollUntilVisible(
      find.text(Disclaimers.general),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text(Disclaimers.contentReview), findsOneWidget);
    expect(find.text(Disclaimers.general), findsOneWidget);
  });

  testWidgets('taslak hafta içerik göstermez', (tester) async {
    await tester.pumpWidget(
      host(
        WeekDetailView(
          week: 12,
          content: week(status: ContentStatus.draft),
          sources: [source],
          onOpenSource: (_) {},
        ),
      ),
    );
    expect(find.text(preparing), findsOneWidget);
    expect(find.text('Bebek metni.'), findsNothing);
    expect(find.text('Örnek Rehber'), findsNothing);
  });

  testWidgets('olmayan hafta hazırlanıyor der', (tester) async {
    await tester.pumpWidget(
      host(
        WeekDetailView(
          week: 30,
          content: null,
          sources: const [],
          onOpenSource: (_) {},
        ),
      ),
    );
    expect(find.text(preparing), findsOneWidget);
  });

  testWidgets('kaynağa dokunmak onOpenSource çağırır', (tester) async {
    final opened = <Uri>[];
    await tester.pumpWidget(
      host(
        WeekDetailView(
          week: 12,
          content: week(),
          sources: [source],
          onOpenSource: opened.add,
        ),
      ),
    );
    await tester.ensureVisible(find.text('Örnek Rehber'));
    await tester.tap(find.text('Örnek Rehber'));
    await tester.pump();
    expect(opened, [Uri.parse('https://example.com/rehber')]);
  });
}
