import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:yanibasi_app/app/theme.dart';
import 'package:yanibasi_app/features/content/domain/disclaimers.dart';
import 'package:yanibasi_app/features/symptoms/domain/symptom_log.dart';
import 'package:yanibasi_app/features/symptoms/domain/symptom_type.dart';
import 'package:yanibasi_app/features/symptoms/presentation/symptom_list_view.dart';

Widget host(Widget child) {
  return MaterialApp(
    theme: buildAppTheme(),
    locale: const Locale('tr', 'TR'),
    supportedLocales: const [Locale('tr', 'TR')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    home: MediaQuery(
      data: const MediaQueryData(
        size: Size(360, 800),
        textScaler: TextScaler.linear(1.3),
      ),
      child: Scaffold(body: child),
    ),
  );
}

final items = [
  SymptomLog(
    id: 's1',
    symptom: SymptomType.nausea,
    severity: 3,
    loggedAt: DateTime(2026, 11, 12, 9, 30),
    note: 'sabah',
  ),
  SymptomLog(
    id: 's2',
    symptom: SymptomType.backPain,
    severity: 5,
    loggedAt: DateTime(2026, 11, 11, 20, 0),
  ),
];

void main() {
  setUpAll(() => initializeDateFormatting('tr_TR'));

  testWidgets('liste belirti, şiddet ve tarihi gösterir; uyarı var', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(SymptomListView(items: items, onAdd: () {}, onDelete: (_) async {})),
    );
    expect(find.text('Bulantı'), findsOneWidget);
    expect(find.textContaining('3/5 · Orta'), findsOneWidget);
    expect(find.textContaining('12 Kas'), findsOneWidget);
    expect(find.textContaining('sabah'), findsOneWidget);
    expect(find.textContaining('5/5 · Çok şiddetli'), findsOneWidget);
    expect(find.text(Disclaimers.symptoms), findsOneWidget);
  });

  testWidgets('boş durum ve uyarı görünür', (tester) async {
    var added = 0;
    await tester.pumpWidget(
      host(
        SymptomListView(
          items: const [],
          onAdd: () => added++,
          onDelete: (_) async {},
        ),
      ),
    );
    expect(
      find.text(
        'Henüz belirti kaydı eklemedin. Eklemek için + düğmesine dokun.',
      ),
      findsOneWidget,
    );
    expect(find.text(Disclaimers.symptoms), findsOneWidget);
    await tester.tap(find.text('Belirti ekle'));
    expect(added, 1);
  });

  testWidgets('silme: Vazgeç çağırmaz, Sil çağırır', (tester) async {
    final deleted = <String>[];
    await tester.pumpWidget(
      host(
        SymptomListView(
          items: items,
          onAdd: () {},
          onDelete: (log) async => deleted.add(log.id),
        ),
      ),
    );
    Future<void> openDelete() async {
      await tester.tap(find.byTooltip('İşlemler').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sil'));
      await tester.pumpAndSettle();
    }

    await openDelete();
    await tester.tap(find.text('Vazgeç'));
    await tester.pumpAndSettle();
    expect(deleted, isEmpty);

    await openDelete();
    await tester.tap(
      find.descendant(of: find.byType(AlertDialog), matching: find.text('Sil')),
    );
    await tester.pumpAndSettle();
    expect(deleted, ['s1']);
  });
}
