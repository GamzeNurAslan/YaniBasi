import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/core/errors/app_failure.dart';
import 'package:yanibasi_app/core/supabase/supabase_providers.dart';
import 'package:yanibasi_app/core/time/clock.dart';
import 'package:yanibasi_app/features/content/domain/disclaimers.dart';
import 'package:yanibasi_app/features/symptoms/data/symptom_repository.dart';
import 'package:yanibasi_app/features/symptoms/domain/symptom_log.dart';
import 'package:yanibasi_app/features/symptoms/domain/symptom_type.dart';
import 'package:yanibasi_app/features/symptoms/presentation/symptoms_screen.dart';

import '../../fake/fake_symptom_repository.dart';
import '../../helpers/pump_app.dart';

SymptomLog log(String id, SymptomType type, DateTime at) =>
    SymptomLog(id: id, symptom: type, severity: 2, loggedAt: at);

final userProvider = NotifierProvider<_User, String?>(_User.new);

class _User extends Notifier<String?> {
  @override
  String? build() => 'user-a';

  void set(String? id) => state = id;
}

Future<void> pumpList(
  WidgetTester tester,
  FakeSymptomRepository repo, {
  VoidCallback? onAdd,
  bool settle = true,
}) async {
  tester.view.physicalSize = const Size(400, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpApp(
    SymptomsScreen(onAdd: onAdd),
    overrides: [
      symptomRepositoryProvider.overrideWithValue(repo),
      currentUserIdProvider.overrideWith((ref) => ref.watch(userProvider)),
      clockProvider.overrideWithValue(FixedClock(DateTime(2026, 11, 1, 10))),
    ],
  );
  if (settle) await tester.pumpAndSettle();
}

Future<void> deleteFirst(WidgetTester tester) async {
  await tester.tap(find.byTooltip('İşlemler').first);
  await tester.pumpAndSettle();
  await tester.tap(find.text('Sil').last);
  await tester.pumpAndSettle();
  await tester.tap(find.widgetWithText(FilledButton, 'Sil'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('yükleniyor göstergesi (AC-6)', (tester) async {
    final repo = FakeSymptomRepository()..gate = Completer<void>();
    await pumpList(tester, repo, settle: false);
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    repo.gate!.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('hata: kullanıcı mesajı ve tekrar dene (AC-6)', (tester) async {
    final repo = FakeSymptomRepository()..errorToThrow = const NetworkFailure();
    await pumpList(tester, repo);

    expect(find.text(const NetworkFailure().userMessage), findsOneWidget);

    repo.errorToThrow = null;
    await tester.tap(find.text('Tekrar dene'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Henüz belirti kaydı eklemedin. Eklemek için + düğmesine dokun.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('boş durum ve uyarı metni; ekle onAdd (AC-6)', (tester) async {
    var added = 0;
    await pumpList(tester, FakeSymptomRepository(), onAdd: () => added++);

    expect(
      find.text(
        'Henüz belirti kaydı eklemedin. Eklemek için + düğmesine dokun.',
      ),
      findsOneWidget,
    );
    expect(find.text(Disclaimers.symptoms), findsOneWidget);

    await tester.tap(find.byTooltip('Belirti ekle'));
    expect(added, 1);
  });

  testWidgets('veri: en yeni önce, uyarı metni görünür (AC-6)', (tester) async {
    await pumpList(
      tester,
      FakeSymptomRepository(
        items: [
          log('s1', SymptomType.nausea, DateTime(2026, 10, 30, 9)),
          log('s2', SymptomType.headache, DateTime(2026, 11, 1, 8)),
        ],
      ),
    );

    expect(
      tester.getTopLeft(find.text('Baş ağrısı')).dy,
      lessThan(tester.getTopLeft(find.text('Bulantı')).dy),
    );
    expect(find.text(Disclaimers.symptoms), findsOneWidget);
  });

  testWidgets('silme onaylanınca delete ve liste yenilenir (AC-7)', (
    tester,
  ) async {
    final repo = FakeSymptomRepository(
      items: [log('s1', SymptomType.nausea, DateTime(2026, 10, 30, 9))],
    );
    await pumpList(tester, repo);

    await deleteFirst(tester);

    expect(repo.deleteCalls, 1);
    expect(repo.lastId, 's1');
    expect(
      find.text(
        'Henüz belirti kaydı eklemedin. Eklemek için + düğmesine dokun.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('silme hatası SnackBar, kayıt kalır (AC-7)', (tester) async {
    final repo = FakeSymptomRepository(
      items: [log('s1', SymptomType.nausea, DateTime(2026, 10, 30, 9))],
    );
    await pumpList(tester, repo);

    repo.errorToThrow = const UnauthorizedFailure();
    await deleteFirst(tester);

    expect(find.text(const UnauthorizedFailure().userMessage), findsOneWidget);
    expect(find.text('Bulantı'), findsOneWidget);
  });

  testWidgets('kullanıcı değişince yeniden okunur (AC-10)', (tester) async {
    final repo = FakeSymptomRepository(
      items: [log('s1', SymptomType.nausea, DateTime(2026, 10, 30, 9))],
    );
    await pumpList(tester, repo);
    expect(find.text('Bulantı'), findsOneWidget);

    repo.items.clear();
    final container = ProviderScope.containerOf(
      tester.element(find.byType(SymptomsScreen)),
    );
    container.read(userProvider.notifier).set('user-b');
    await tester.pumpAndSettle();

    expect(repo.listCalls, 2);
    expect(find.text('Bulantı'), findsNothing);
    expect(
      find.text(
        'Henüz belirti kaydı eklemedin. Eklemek için + düğmesine dokun.',
      ),
      findsOneWidget,
    );
  });
}
