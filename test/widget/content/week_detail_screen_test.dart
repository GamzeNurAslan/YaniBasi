import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:yanibasi_app/app/theme.dart';
import 'package:yanibasi_app/core/errors/app_failure.dart';
import 'package:yanibasi_app/features/content/data/weekly_content_source.dart';
import 'package:yanibasi_app/features/content/domain/weekly_content.dart';
import 'package:yanibasi_app/features/content/presentation/week_detail_screen.dart';

class FakeWeeklyContentSource implements WeeklyContentSource {
  FakeWeeklyContentSource(this.file);

  WeeklyContentFile? file;
  Object? errorToThrow;

  @override
  Future<WeeklyContentFile> load() async {
    if (errorToThrow != null) throw errorToThrow!;
    return file!;
  }
}

WeeklyContentFile fileWith(String url) => WeeklyContentFile(
  schemaVersion: 1,
  contentVersion: '2026-10-26',
  sources: [
    ContentSource(
      id: 'k1',
      title: 'Örnek Rehber',
      publisher: 'Örnek Kurum',
      url: url,
      accessedOn: DateTime(2026, 10, 17),
    ),
  ],
  weeks: [
    WeekContent(
      week: 12,
      status: ContentStatus.published,
      title: 'On ikinci hafta',
      baby: 'Bebek metni.',
      mother: 'Anne metni.',
      tips: const ['Öneri'],
      sourceIds: const ['k1', 'bilinmeyen'],
      writtenBy: 'Yazar',
      reviewedBy: 'Gözden geçiren',
      reviewedOn: DateTime(2026, 11, 5),
    ),
    const WeekContent(
      week: 16,
      status: ContentStatus.draft,
      title: 'Taslak',
      baby: 'b',
      mother: 'm',
      tips: [],
      sourceIds: ['k1'],
      writtenBy: 'Yazar',
    ),
  ],
);

Future<void> pump(
  WidgetTester tester,
  FakeWeeklyContentSource source, {
  int week = 12,
  Future<bool> Function(Uri)? openUrl,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [weeklyContentSourceProvider.overrideWithValue(source)],
      child: MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: WeekDetailScreen(week: week, openUrl: openUrl),
        ),
      ),
    ),
  );
}

void main() {
  setUpAll(() => initializeDateFormatting('tr_TR'));

  testWidgets('yükleniyor göstergesi, sonra içerik', (tester) async {
    final source = FakeWeeklyContentSource(fileWith('https://example.com'));
    await pump(tester, source);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('On ikinci hafta'), findsOneWidget);
    expect(find.text('Örnek Rehber'), findsOneWidget);
  });

  testWidgets('taslak hafta hazırlanıyor gösterir', (tester) async {
    final source = FakeWeeklyContentSource(fileWith('https://example.com'));
    await pump(tester, source, week: 16);
    await tester.pumpAndSettle();
    expect(find.text('Bu hafta için içerik hazırlanıyor.'), findsOneWidget);
    expect(find.text('Taslak'), findsNothing);
  });

  testWidgets('yükleme hatası userMessageOf ile gösterilir, tekrar dene var', (
    tester,
  ) async {
    final source = FakeWeeklyContentSource(fileWith('https://example.com'))
      ..errorToThrow = const FormatException('/secret/path bozuk');
    await pump(tester, source);
    await tester.pumpAndSettle();
    expect(
      find.text(userMessageOf(const FormatException('x'))),
      findsOneWidget,
    );
    expect(find.textContaining('secret'), findsNothing);
    expect(find.text('Tekrar dene'), findsOneWidget);

    source.errorToThrow = null;
    await tester.tap(find.text('Tekrar dene'));
    await tester.pumpAndSettle();
    expect(find.text('On ikinci hafta'), findsOneWidget);
  });

  testWidgets('kaynak https ile açılır', (tester) async {
    final opened = <Uri>[];
    final source = FakeWeeklyContentSource(
      fileWith('https://example.com/rehber'),
    );
    await pump(
      tester,
      source,
      openUrl: (uri) async {
        opened.add(uri);
        return true;
      },
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Örnek Rehber'));
    await tester.tap(find.text('Örnek Rehber'));
    await tester.pumpAndSettle();
    expect(opened, [Uri.parse('https://example.com/rehber')]);
    expect(find.text('Bağlantı açılamadı.'), findsNothing);
  });

  testWidgets('açılamayan bağlantıda SnackBar gösterilir', (tester) async {
    final source = FakeWeeklyContentSource(fileWith('https://example.com'));
    await pump(tester, source, openUrl: (_) async => false);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Örnek Rehber'));
    await tester.tap(find.text('Örnek Rehber'));
    await tester.pump();
    expect(find.text('Bağlantı açılamadı.'), findsOneWidget);
  });

  testWidgets('https olmayan bağlantı açılmaz', (tester) async {
    var called = false;
    final source = FakeWeeklyContentSource(fileWith('http://example.com'));
    await pump(
      tester,
      source,
      openUrl: (_) async {
        called = true;
        return true;
      },
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Örnek Rehber'));
    await tester.tap(find.text('Örnek Rehber'));
    await tester.pump();
    expect(called, isFalse);
    expect(find.text('Bağlantı açılamadı.'), findsOneWidget);
  });
}
