import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/core/supabase/supabase_providers.dart';
import 'package:yanibasi_app/features/checklist/data/checklist_repository.dart';
import 'package:yanibasi_app/features/checklist/domain/checklist.dart';
import 'package:yanibasi_app/features/checklist/presentation/checklist_screen.dart';
import 'package:yanibasi_app/features/pregnancy/data/pregnancy_repository.dart';
import 'package:yanibasi_app/features/pregnancy/domain/pregnancy.dart';

import '../../fake/fake_checklist_repository.dart';
import '../../fake/fake_pregnancy_repository.dart';
import '../../helpers/pump_app.dart';

const _template = ChecklistTemplate(
  listKey: 'hospital_bag',
  groupTitles: {'belgeler': 'Belgeler', 'anne': 'Senin için'},
  items: [
    ChecklistTemplateItem(
      key: 'kimlik_karti',
      title: 'Kimlik kartı',
      group: 'belgeler',
    ),
    ChecklistTemplateItem(key: 'sabahlik', title: 'Sabahlık', group: 'anne'),
  ],
);

Pregnancy get _pregnancy => Pregnancy(
  id: 'p1',
  status: PregnancyStatus.active,
  lmpDate: DateTime(2026, 5, 17),
);

Future<FakeChecklistRepository> pumpScreen(
  WidgetTester tester, {
  Set<String> done = const {},
  Pregnancy? active,
  bool noPregnancy = false,
}) async {
  tester.view.physicalSize = const Size(400, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final repo = FakeChecklistRepository(
    template: _template,
    completed: {'p1': done},
  );
  await tester.pumpApp(
    const ChecklistScreen(),
    overrides: [
      checklistRepositoryProvider.overrideWithValue(repo),
      pregnancyRepositoryProvider.overrideWithValue(
        FakePregnancyRepository(
          active: noPregnancy ? null : active ?? _pregnancy,
        ),
      ),
      currentUserIdProvider.overrideWithValue('user-a'),
    ],
  );
  await tester.pumpAndSettle();
  return repo;
}

void main() {
  testWidgets('liste, grup başlıkları ve ilerleme görünür', (tester) async {
    await pumpScreen(tester, done: {'sabahlik'});
    // YT5.F1: kategoriler bölümlü kontrolde, kendi sayaçlarıyla.
    expect(find.textContaining('Belgeler'), findsOneWidget);
    expect(find.textContaining('Senin için'), findsOneWidget);
    expect(find.text('1/2 hazır'), findsOneWidget);
  });

  testWidgets('işaretle: mark çağrılır, liste yeniden okunur', (tester) async {
    final repo = await pumpScreen(tester);
    final fetchesBefore = repo.fetchCalls;
    await tester.tap(find.text('Kimlik kartı'));
    await tester.pumpAndSettle();
    expect(repo.markCalls, 1);
    expect(repo.lastPregnancyId, 'p1');
    expect(repo.lastItemKey, 'kimlik_karti');
    expect(repo.completed['p1'], contains('kimlik_karti'));
    expect(repo.fetchCalls, greaterThan(fetchesBefore));
    expect(find.text('1/2 hazır'), findsOneWidget);
  });

  testWidgets('işareti kaldır: unmark çağrılır', (tester) async {
    final repo = await pumpScreen(tester, done: {'kimlik_karti'});
    await tester.tap(find.text('Kimlik kartı'));
    await tester.pumpAndSettle();
    expect(repo.unmarkCalls, 1);
    expect(repo.completed['p1'], isNot(contains('kimlik_karti')));
    expect(find.text('0/2 hazır'), findsOneWidget);
  });

  testWidgets('hata: işaret geri alınır, ham hata görünmez', (tester) async {
    final repo = await pumpScreen(tester);
    repo.errorToThrow = Exception('veritabanı ayrıntısı');
    await tester.tap(find.text('Kimlik kartı'));
    await tester.pumpAndSettle();
    expect(find.text('0/2 hazır'), findsOneWidget);
    expect(find.text('Kaydedilemedi, tekrar dene.'), findsOneWidget);
    expect(find.textContaining('veritabanı'), findsNothing);
    expect(repo.completed['p1'], isNot(contains('kimlik_karti')));
  });

  testWidgets('aktif gebelik yoksa kayıt yapılmaz ve geri alınır', (
    tester,
  ) async {
    final repo = await pumpScreen(tester, noPregnancy: true);
    await tester.tap(find.text('Kimlik kartı'));
    await tester.pumpAndSettle();
    expect(repo.markCalls, 0);
    expect(find.text('0/2 hazır'), findsOneWidget);
    expect(find.text('Kaydedilemedi, tekrar dene.'), findsOneWidget);
  });

  testWidgets('liste yüklenemezse Tekrar dene görünür', (tester) async {
    tester.view.physicalSize = const Size(400, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final repo = FakeChecklistRepository(template: _template)
      ..errorToThrow = Exception('x');
    await tester.pumpApp(
      const ChecklistScreen(),
      overrides: [
        checklistRepositoryProvider.overrideWithValue(repo),
        pregnancyRepositoryProvider.overrideWithValue(
          FakePregnancyRepository(active: _pregnancy),
        ),
        currentUserIdProvider.overrideWithValue('user-a'),
      ],
    );
    await tester.pumpAndSettle();
    expect(find.text('Tekrar dene'), findsOneWidget);
  });
}
