import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/app/theme.dart';
import 'package:yanibasi_app/features/content/domain/weekly_content.dart';
import 'package:yanibasi_app/features/content/presentation/weekly_content_card.dart';

WeekContent weekContent({
  int week = 24,
  ContentStatus status = ContentStatus.published,
  String baby = 'Bebeğin akciğerleri gelişiyor.',
}) {
  return WeekContent(
    week: week,
    status: status,
    title: '$week. hafta',
    baby: baby,
    mother: 'Anne metni',
    tips: const [],
    sourceIds: const [],
    writtenBy: 'Test',
  );
}

Future<void> pumpCard(
  WidgetTester tester, {
  required int week,
  WeekContent? content,
  VoidCallback? onOpen,
  double scale = 1.0,
}) {
  return tester.pumpWidget(
    MaterialApp(
      theme: buildAppTheme(),
      home: MediaQuery(
        data: MediaQueryData(
          size: const Size(360, 800),
          textScaler: TextScaler.linear(scale),
        ),
        child: Scaffold(
          body: WeeklyContentCard(
            week: week,
            content: content,
            onOpen: onOpen ?? () {},
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('yayımlanmış içerik: başlık, özet ve Devamını oku', (
    tester,
  ) async {
    await pumpCard(tester, week: 24, content: weekContent());

    expect(find.text('24. hafta'), findsOneWidget);
    expect(find.text('Bebeğin akciğerleri gelişiyor.'), findsOneWidget);
    expect(find.text('Devamını oku'), findsOneWidget);
    expect(find.textContaining('hazırlanıyor'), findsNothing);
  });

  testWidgets('taslak içerik gösterilmez', (tester) async {
    await pumpCard(
      tester,
      week: 24,
      content: weekContent(status: ContentStatus.draft),
    );

    expect(find.text('24. hafta için içerik hazırlanıyor.'), findsOneWidget);
    expect(find.text('Bebeğin akciğerleri gelişiyor.'), findsNothing);
    expect(find.text('Devamını oku'), findsNothing);
  });

  testWidgets('içerik yok: hazırlanıyor', (tester) async {
    await pumpCard(tester, week: 7);
    expect(find.text('7. hafta için içerik hazırlanıyor.'), findsOneWidget);
  });

  testWidgets('özet en fazla iki satır, taşan kısım üç nokta ile kesilir', (
    tester,
  ) async {
    final long = List.filled(40, 'sözcük').join(' ');
    await pumpCard(tester, week: 24, content: weekContent(baby: long));

    final summary = tester.widget<Text>(find.text(long));
    expect(summary.maxLines, 2);
    expect(summary.overflow, TextOverflow.ellipsis);
  });

  testWidgets('kısa metin olduğu gibi gösterilir', (tester) async {
    await pumpCard(tester, week: 24, content: weekContent());
    expect(find.text('Bebeğin akciğerleri gelişiyor.'), findsOneWidget);
    expect(find.textContaining('…'), findsNothing);
  });

  testWidgets('üst etiket büyük harfle görünür', (tester) async {
    await pumpCard(tester, week: 24, content: weekContent());
    expect(find.text('BU HAFTA OKUYABİLECEĞİN'), findsOneWidget);
  });

  testWidgets('kart ve düğme onOpen çağırır', (tester) async {
    var opened = 0;
    await pumpCard(
      tester,
      week: 24,
      content: weekContent(),
      onOpen: () => opened++,
    );
    await tester.tap(find.text('Devamını oku'));
    await tester.tap(find.text('24. hafta'));
    expect(opened, 2);
  });

  testWidgets('içerik yokken de kart dokunulabilir', (tester) async {
    var opened = 0;
    await pumpCard(tester, week: 7, onOpen: () => opened++);
    await tester.tap(find.textContaining('hazırlanıyor'));
    expect(opened, 1);
  });

  testWidgets('1,3 yazı ölçeğinde taşma yok', (tester) async {
    await pumpCard(
      tester,
      week: 24,
      content: weekContent(baby: List.filled(40, 'sözcük').join(' ')),
      scale: 1.3,
    );
    expect(tester.takeException(), isNull);
  });
}
