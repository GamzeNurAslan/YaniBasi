import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/app/theme.dart';
import 'package:yanibasi_app/core/storage/local_store.dart';
import 'package:yanibasi_app/core/supabase/supabase_providers.dart';
import 'package:yanibasi_app/core/time/clock.dart';
import 'package:yanibasi_app/features/tools/domain/local_models.dart';
import 'package:yanibasi_app/features/tools/presentation/baby_names_view.dart';
import 'package:yanibasi_app/features/tools/presentation/birth_plan_view.dart';
import 'package:yanibasi_app/features/tools/presentation/contact_call_button.dart';
import 'package:yanibasi_app/features/tools/presentation/emergency_contact_view.dart';
import 'package:yanibasi_app/features/tools/presentation/routine_view.dart';
import 'package:yanibasi_app/features/tools/presentation/tools_screen.dart';
import 'package:yanibasi_app/features/tools/presentation/water_view.dart';

import '../../helpers/finders.dart';

Widget host(Widget child, {List<Override> overrides = const []}) =>
    ProviderScope(
      overrides: overrides,
      child: MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(body: child),
      ),
    );

void main() {
  group('rapor anahtarı', raporAnahtariTestleri);
  group('yakınlık', yakinlikWidgetTestleri);
  testWidgets('yakın kişi: kaydet, ara, kaldır', (tester) async {
    EmergencyContact? saved;
    EmergencyContact? called;
    var cleared = false;
    await tester.pumpWidget(
      host(
        EmergencyContactView(
          contact: null,
          onSave: (c) async => saved = c,
          onClear: () async => cleared = true,
          onCall: (c) => called = c,
        ),
      ),
    );
    expect(find.text(EmergencyContactView.note), findsOneWidget);

    await tester.tap(find.text('Kaydet'));
    await tester.pump();
    expect(find.text('Adı yaz.'), findsOneWidget);
    expect(saved, isNull);

    await tester.enterText(labeledField('Adı'), 'Eşim');
    await tester.enterText(labeledField('Telefon'), '0532 123 45 67');
    // YT6.2: önizleme eklendi, Kaydet aşağıda.
    await tester.ensureVisible(find.text('Kaydet'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kaydet'));
    await tester.pump();
    expect(saved?.name, 'Eşim');
    expect(saved?.dialNumber, '05321234567');
    expect(saved?.relation, isNull);

    await tester.pumpWidget(
      host(
        EmergencyContactView(
          contact: saved,
          onSave: (c) async => saved = c,
          onClear: () async => cleared = true,
          onCall: (c) => called = c,
        ),
      ),
    );
    await tester.tap(find.text('Eşim kişisini ara'));
    expect(called?.name, 'Eşim');
    await tester.tap(find.text('Kaldır'));
    await tester.pump();
    expect(cleared, isTrue);
  });

  testWidgets('ana sayfa yakın butonu: kişi varsa görünür, aramayı başlatır', (
    tester,
  ) async {
    final store = InMemoryLocalStore();
    await store.write(
      userKey('user-a', 'contact'),
      const EmergencyContact(name: 'Eşim', phone: '05321234567').toJsonString(),
    );
    await tester.pumpWidget(
      host(
        const ContactCallButton(),
        overrides: [
          localStoreProvider.overrideWithValue(store),
          currentUserIdProvider.overrideWithValue('user-a'),
        ],
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Eşim kişisini ara'), findsOneWidget);
  });

  testWidgets('ana sayfa yakın butonu: kişi yoksa görünmez', (tester) async {
    await tester.pumpWidget(
      host(
        const ContactCallButton(),
        overrides: [currentUserIdProvider.overrideWithValue('user-a')],
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('kişisini ara'), findsNothing);
  });

  testWidgets('doğum planı: seçim ve not', (tester) async {
    final chosen = <String, String?>{};
    String? note;
    await tester.pumpWidget(
      host(
        BirthPlanView(
          plan: const BirthPlan(choices: {'companion': 'Eşim'}),
          onChoose: (k, o) => chosen[k] = o,
          onSaveNote: (n) => note = n,
        ),
      ),
    );
    expect(find.text('1/5 cevaplandı'), findsOneWidget);
    await tester.tap(find.text('Annem'));
    expect(chosen['companion'], 'Annem');
    await tester.tap(find.text('Eşim'));
    expect(chosen['companion'], isNull);

    await tester.scrollUntilVisible(
      find.text('Notu kaydet'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(find.byType(TextFormField), 'Müzik çalsın');
    await tester.tap(find.text('Notu kaydet'));
    expect(note, 'Müzik çalsın');
    expect(find.text(BirthPlanView.note), findsOneWidget);
  });

  testWidgets('su: ekle, geri al, hedef', (tester) async {
    var count = 2;
    var goal = 8;
    late StateSetter set;
    await tester.pumpWidget(
      host(
        StatefulBuilder(
          builder: (context, setState) {
            set = setState;
            return WaterView(
              count: count,
              goal: goal,
              onAdd: (d) => set(() => count += d),
              onGoalChanged: (g) => set(() => goal = g),
            );
          },
        ),
      ),
    );
    expect(find.text('2 / 8 bardak'), findsOneWidget);
    await tester.tap(find.text('Bir bardak ekle'));
    await tester.pumpAndSettle();
    expect(find.text('3 / 8 bardak'), findsOneWidget);
    await tester.tap(find.text('Bir bardak geri al'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Hedefi artır'));
    await tester.pumpAndSettle();
    expect(find.text('2 / 9 bardak'), findsOneWidget);
    expect(find.text(WaterView.note), findsOneWidget);
  });

  testWidgets('rutin: boşken uyarı, ekle, işaretle, sil', (tester) async {
    final added = <String>[];
    final toggled = <int>[];
    final removed = <int>[];
    await tester.pumpWidget(
      host(
        RoutineView(
          items: const [RoutineItem(1, 'Yürüyüş')],
          done: const {1},
          onToggle: toggled.add,
          onAdd: added.add,
          onRemove: removed.add,
        ),
      ),
    );
    expect(find.text('Bugün 1/1 tamam'), findsOneWidget);
    await tester.tap(find.text('Yürüyüş'));
    expect(toggled, [1]);
    await tester.tap(find.byTooltip('Yürüyüş maddesini sil'));
    expect(removed, [1]);
    await tester.enterText(find.byType(TextFormField), 'Su iç');
    await tester.tap(find.text('Ekle'));
    expect(added, ['Su iç']);
    expect(find.text(RoutineView.note), findsOneWidget);
  });

  testWidgets('isimler: boş durum, favori ve sil', (tester) async {
    await tester.pumpWidget(
      host(
        BabyNamesView(
          names: const [],
          onAdd: (_) {},
          onToggleFavorite: (_) {},
          onRemove: (_) {},
        ),
      ),
    );
    expect(find.textContaining('Henüz isim eklemedin'), findsOneWidget);

    final fav = <String>[];
    final removed = <String>[];
    final added = <String>[];
    await tester.pumpWidget(
      host(
        BabyNamesView(
          names: const [BabyName('Elif')],
          onAdd: added.add,
          onToggleFavorite: fav.add,
          onRemove: removed.add,
        ),
      ),
    );
    await tester.tap(find.byTooltip('Elif favori yap'));
    await tester.tap(find.byTooltip('Elif ismini sil'));
    await tester.enterText(find.byType(TextFormField), 'Defne');
    await tester.tap(find.text('Ekle'));
    expect(fav, ['Elif']);
    expect(removed, ['Elif']);
    expect(added, ['Defne']);
  });

  testWidgets(
    'su ekranı değeri kullanıcıya özel saklar ve gün değişince sıfırlar',
    (tester) async {
      final store = InMemoryLocalStore();
      var clock = FixedClock(DateTime(2026, 11, 29, 9));
      List<Override> overrides() => [
        localStoreProvider.overrideWithValue(store),
        currentUserIdProvider.overrideWithValue('user-a'),
        clockProvider.overrideWithValue(clock),
      ];

      await tester.pumpWidget(
        ProviderScope(
          overrides: overrides(),
          child: MaterialApp(theme: buildAppTheme(), home: const WaterScreen()),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bir bardak ekle'));
      await tester.pumpAndSettle();
      expect(find.text('1 / 8 bardak'), findsOneWidget);
      expect(await store.read(userKey('user-a', 'water')), isNotNull);
      expect(await store.read(userKey('user-b', 'water')), isNull);

      clock = FixedClock(DateTime(2026, 11, 30, 9));
      await tester.pumpWidget(
        ProviderScope(
          key: UniqueKey(),
          overrides: overrides(),
          child: MaterialApp(theme: buildAppTheme(), home: const WaterScreen()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('0 / 8 bardak'), findsOneWidget);
    },
  );

  testWidgets('araçlar listesi sekiz aracı gösterir', (tester) async {
    await tester.pumpWidget(host(ToolsView(onOpen: (_) {})));
    for (final title in [
      'Yakınımı ara',
      'Doğum planım',
      'Su takibi',
      'Günlük rutin',
      'Bebek isimleri',
    ]) {
      await tester.scrollUntilVisible(
        find.text(title),
        100,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text(title), findsOneWidget);
    }
  });

  testWidgets('kasılma geçmişi saklanır ve yeniden açılınca görünür', (
    tester,
  ) async {
    final store = InMemoryLocalStore();
    var clock = FixedClock(DateTime(2026, 11, 29, 10));
    Widget app() => ProviderScope(
      key: UniqueKey(),
      overrides: [
        localStoreProvider.overrideWithValue(store),
        currentUserIdProvider.overrideWithValue('user-a'),
        clockProvider.overrideWithValue(clock),
      ],
      child: MaterialApp(
        theme: buildAppTheme(),
        home: const ContractionTimerScreen(),
      ),
    );

    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kasılma başladı'));
    await tester.pump();
    clock = FixedClock(DateTime(2026, 11, 29, 10, 0, 45));
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(find.textContaining('. kasılma ·'), findsNothing);

    // Süren kasılma saklanmaz; bitirilen saklanır.
    await tester.tap(find.text('Kasılma başladı'));
    await tester.pump();
    await tester.tap(find.text('Kasılma bitti'));
    await tester.pumpAndSettle();
    expect(find.textContaining('1. kasılma ·'), findsOneWidget);
    expect(await store.read(userKey('user-a', 'contractions')), isNotNull);

    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(find.textContaining('1. kasılma ·'), findsOneWidget);

    await tester.tap(find.text('Sıfırla'));
    await tester.pumpAndSettle();
    expect(await store.read(userKey('user-a', 'contractions')), isNull);
  });

  testWidgets('tekme sayısı saklanır, ertesi gün sıfırlanır', (tester) async {
    final store = InMemoryLocalStore();
    var clock = FixedClock(DateTime(2026, 11, 29, 10));
    Widget app() => ProviderScope(
      key: UniqueKey(),
      overrides: [
        localStoreProvider.overrideWithValue(store),
        currentUserIdProvider.overrideWithValue('user-a'),
        clockProvider.overrideWithValue(clock),
      ],
      child: MaterialApp(
        theme: buildAppTheme(),
        home: const KickCounterScreen(),
      ),
    );

    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tekme'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tekme'));
    await tester.pumpAndSettle();
    expect(find.text('2'), findsOneWidget);

    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(find.text('2'), findsOneWidget);

    clock = FixedClock(DateTime(2026, 11, 30, 8));
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(find.text('0'), findsOneWidget);
  });
}

void yakinlikWidgetTestleri() {
  testWidgets('YT6.2: yakınlık seçilir, kaydedilir, önizlemede görünür', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    EmergencyContact? saved;
    await tester.pumpWidget(
      host(
        EmergencyContactView(
          contact: null,
          onSave: (c) async => saved = c,
          onClear: () async {},
          onCall: (_) {},
        ),
      ),
    );
    await tester.enterText(labeledField('Adı'), 'Mehmet');
    await tester.enterText(labeledField('Telefon'), '0532 123 45 67');
    await tester.tap(find.widgetWithText(ChoiceChip, 'Eşim'));
    await tester.pump();
    expect(find.text('Mehmet kişisini ara · eşim'), findsOneWidget);
    await tester.ensureVisible(find.text('Kaydet'));
    await tester.tap(find.text('Kaydet'));
    await tester.pump();
    expect(saved?.relation, 'Eşim');
  });
}

void raporAnahtariTestleri() {
  testWidgets('YT6.3: "Doktor raporuna ekle" anahtarı çağrılır', (
    tester,
  ) async {
    bool? value;
    await tester.pumpWidget(
      host(
        BirthPlanView(
          plan: const BirthPlan(),
          onChoose: (_, _) {},
          onSaveNote: (_) {},
          onIncludeInReport: (v) => value = v,
        ),
      ),
    );
    expect(find.text('Tercihlerin, tek sayfada'), findsOneWidget);
    await tester.tap(find.text('Doktor raporuna ekle'));
    expect(value, isTrue);
  });

  testWidgets('anahtar callback verilmezse görünmez', (tester) async {
    await tester.pumpWidget(
      host(
        BirthPlanView(
          plan: const BirthPlan(),
          onChoose: (_, _) {},
          onSaveNote: (_) {},
        ),
      ),
    );
    expect(find.text('Doktor raporuna ekle'), findsNothing);
  });
}
