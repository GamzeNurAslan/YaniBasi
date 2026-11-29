import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/app/theme.dart';
import 'package:yanibasi_app/features/appointments/domain/appointment_question.dart';
import 'package:yanibasi_app/features/appointments/presentation/appointment_questions_view.dart';

import '../../helpers/finders.dart';

AppointmentQuestion q(
  String id,
  String text, {
  bool asked = false,
  String? note,
}) => AppointmentQuestion(
  id: id,
  appointmentId: 'a1',
  question: text,
  answerNote: note,
  isAsked: asked,
  position: 0,
);

class Calls {
  final added = <String>[];
  final edited = <(String, String)>[];
  final toggled = <(String, bool)>[];
  final reordered = <List<String>>[];
  final deleted = <String>[];
  final notes = <(String, String)>[];
}

Widget host(
  Calls calls, {
  List<AppointmentQuestion> questions = const [],
  bool readOnly = false,
  bool emphasize = false,
}) {
  return MaterialApp(
    theme: buildAppTheme(),
    home: MediaQuery(
      data: const MediaQueryData(
        size: Size(360, 800),
        textScaler: TextScaler.linear(1.3),
      ),
      // YT.F2: görünüm iç kaydırma yapmaz; detay sayfasındaki gibi kaydırılan
      // bir sayfanın içinde çizilir.
      child: Scaffold(
        body: SingleChildScrollView(
          child: AppointmentQuestionsView(
            questions: questions,
            readOnly: readOnly,
            emphasizeAnswerNote: emphasize,
            onAdd: (t) async => calls.added.add(t),
            onEditText: (id, t) async => calls.edited.add((id, t)),
            onToggleAsked: (id, v) async => calls.toggled.add((id, v)),
            onReorder: (ids) async => calls.reordered.add(ids),
            onDelete: (id) async => calls.deleted.add(id),
            onEditAnswerNote: (id, n) async => calls.notes.add((id, n)),
          ),
        ),
      ),
    ),
  );
}

void main() {
  group('yeni görünüm', yeniGorunumTestleri);
  testWidgets('boş liste: boş durum metni görünür', (tester) async {
    await tester.pumpWidget(host(Calls()));
    expect(
      find.text('Doktoruna sormak istediklerini buraya not al.'),
      findsOneWidget,
    );
  });

  testWidgets('ekleme: metin onAdd ile gider ve alan temizlenir', (
    tester,
  ) async {
    final calls = Calls();
    await tester.pumpWidget(host(calls));
    await tester.enterText(
      find.byType(TextFormField),
      '  Vitamin almalı mıyım? ',
    );
    await tester.tap(find.text('Ekle'));
    await tester.pump();
    expect(calls.added, ['Vitamin almalı mıyım?']);
    expect(find.text('Vitamin almalı mıyım?'), findsNothing);
  });

  testWidgets('boş veya boşluk: eklenmez, hata görünür', (tester) async {
    final calls = Calls();
    await tester.pumpWidget(host(calls));
    await tester.tap(find.text('Ekle'));
    await tester.pump();
    expect(find.text('Soru boş olamaz.'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), '   ');
    await tester.tap(find.text('Ekle'));
    await tester.pump();
    expect(calls.added, isEmpty);
  });

  testWidgets('501 karakter eklenmez, 500 eklenir', (tester) async {
    final calls = Calls();
    await tester.pumpWidget(host(calls));
    await tester.enterText(find.byType(TextFormField), 'a' * 501);
    await tester.tap(find.text('Ekle'));
    await tester.pump();
    expect(find.text('Soru en fazla 500 karakter olabilir.'), findsOneWidget);
    expect(calls.added, isEmpty);
    await tester.enterText(find.byType(TextFormField), 'a' * 500);
    await tester.tap(find.text('Ekle'));
    await tester.pump();
    expect(calls.added, ['a' * 500]);
  });

  testWidgets('soruldu işaretleme onToggleAsked çağırır', (tester) async {
    final calls = Calls();
    await tester.pumpWidget(host(calls, questions: [q('q1', 'Birinci')]));
    await tester.tap(find.byType(Checkbox));
    await tester.pump();
    expect(calls.toggled, [('q1', true)]);
    expect(find.text('Soruldu'), findsOneWidget);
  });

  testWidgets('sürükleme: yeni sıra kimliklerle bildirilir', (tester) async {
    final calls = Calls();
    await tester.pumpWidget(
      host(calls, questions: [q('q1', 'Birinci'), q('q2', 'İkinci')]),
    );
    await tester.drag(
      find.byIcon(Icons.drag_handle).first,
      const Offset(0, 400),
    );
    await tester.pumpAndSettle();
    expect(calls.reordered, [
      ['q2', 'q1'],
    ]);
  });

  testWidgets('silme: Vazgeç çağırmaz, Sil çağırır', (tester) async {
    final calls = Calls();
    await tester.pumpWidget(host(calls, questions: [q('q1', 'Birinci')]));
    await tester.tap(find.byTooltip('Soruyu sil'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Vazgeç'));
    await tester.pumpAndSettle();
    expect(calls.deleted, isEmpty);
    await tester.tap(find.byTooltip('Soruyu sil'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Sil'));
    await tester.pumpAndSettle();
    expect(calls.deleted, ['q1']);
  });

  testWidgets('düzenleme: geçerli metin kaydedilir, boş kaydedilmez', (
    tester,
  ) async {
    final calls = Calls();
    await tester.pumpWidget(host(calls, questions: [q('q1', 'Birinci')]));
    await tester.tap(find.byTooltip('Soruyu düzenle'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('edit_question_field')), '');
    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle();
    expect(calls.edited, isEmpty);
    expect(find.text('Soru boş olamaz.'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('edit_question_field')),
      ' Yeni metin ',
    );
    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle();
    expect(calls.edited, [('q1', 'Yeni metin')]);
  });

  testWidgets('readOnly: ekleme, sürükleme, düzenle ve sil yok', (
    tester,
  ) async {
    final calls = Calls();
    await tester.pumpWidget(
      host(calls, questions: [q('q1', 'Birinci')], readOnly: true),
    );
    expect(find.text('Birinci'), findsOneWidget);
    expect(find.text('Ekle'), findsNothing);
    expect(find.byType(TextFormField), findsNothing);
    expect(find.byIcon(Icons.drag_handle), findsNothing);
    expect(find.byTooltip('Soruyu düzenle'), findsNothing);
    expect(find.byTooltip('Soruyu sil'), findsNothing);
    expect(tester.widget<Checkbox>(find.byType(Checkbox)).onChanged, isNull);
  });

  testWidgets('360 dp ve 1.3 yazı ölçeğinde taşma yok', (tester) async {
    await tester.pumpWidget(
      host(
        Calls(),
        questions: [
          q('q1', 'Uzun bir soru ' * 20),
          q('q2', 'Kısa', asked: true),
        ],
      ),
    );
    expect(tester.takeException(), isNull);
  });

  group('cevap notu', () {
    testWidgets('ekleme: trim edilmiş not onEditAnswerNote ile gider', (
      tester,
    ) async {
      final calls = Calls();
      await tester.pumpWidget(host(calls, questions: [q('q1', 'Birinci')]));
      await tester.tap(find.byTooltip('Cevap notu ekle'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('edit_answer_note_field')),
        '  Haftada üç kez yürü ',
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Kaydet'));
      await tester.pumpAndSettle();
      expect(calls.notes, [('q1', 'Haftada üç kez yürü')]);
    });

    testWidgets('2001 karakter kaydedilmez, 2000 kaydedilir', (tester) async {
      final calls = Calls();
      await tester.pumpWidget(host(calls, questions: [q('q1', 'Birinci')]));
      await tester.tap(find.byTooltip('Cevap notu ekle'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('edit_answer_note_field')),
        'a' * 2001,
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Kaydet'));
      await tester.pumpAndSettle();
      expect(find.text('Not en fazla 2000 karakter olabilir.'), findsOneWidget);
      expect(calls.notes, isEmpty);
      await tester.enterText(
        find.byKey(const Key('edit_answer_note_field')),
        'a' * 2000,
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Kaydet'));
      await tester.pumpAndSettle();
      expect(calls.notes, [('q1', 'a' * 2000)]);
    });

    testWidgets('kayıtlı not görünür, diyalog onunla açılır, boş temizler', (
      tester,
    ) async {
      final calls = Calls();
      await tester.pumpWidget(
        host(calls, questions: [q('q1', 'Birinci', note: 'Demir al')]),
      );
      expect(find.text('Demir al'), findsOneWidget);
      await tester.tap(find.byTooltip('Cevap notunu düzenle'));
      await tester.pumpAndSettle();
      expect(labeledField('Demir al'), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('edit_answer_note_field')),
        '   ',
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Kaydet'));
      await tester.pumpAndSettle();
      expect(calls.notes, [('q1', '')]);
    });

    testWidgets('Vazgeç callback çağırmaz', (tester) async {
      final calls = Calls();
      await tester.pumpWidget(host(calls, questions: [q('q1', 'Birinci')]));
      await tester.tap(find.byTooltip('Cevap notu ekle'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Vazgeç'));
      await tester.pumpAndSettle();
      expect(calls.notes, isEmpty);
    });

    testWidgets('tamamlanmış randevuda başlık not yokken de görünür', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(Calls(), questions: [q('q1', 'Birinci')], emphasize: true),
      );
      expect(find.text('Doktorun cevabı / notun'), findsOneWidget);
    });

    testWidgets('tamamlanmamışta not yokken başlık görünmez', (tester) async {
      await tester.pumpWidget(host(Calls(), questions: [q('q1', 'Birinci')]));
      expect(find.text('Doktorun cevabı / notun'), findsNothing);
    });

    testWidgets('readOnly: not görünür, düzenleme düğmesi yok', (tester) async {
      await tester.pumpWidget(
        host(
          Calls(),
          questions: [q('q1', 'Birinci', note: 'Eski not')],
          readOnly: true,
        ),
      );
      expect(find.text('Eski not'), findsOneWidget);
      expect(find.byTooltip('Cevap notunu düzenle'), findsNothing);
      expect(find.byTooltip('Cevap notu ekle'), findsNothing);
    });
  });
}

void yeniGorunumTestleri() {
  testWidgets('YT.F2: kesikli ekleme alanı ipucu ve alt not görünür', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(Calls(), questions: [q('q1', 'Birinci'), q('q2', 'İkinci')]),
    );
    expect(find.text('Yeni bir soru yaz'), findsOneWidget);
    expect(
      find.text(
        'Soruldu olarak işaretlediğinde cevabını kısa bir notla '
        'kaydedebilirsin.',
      ),
      findsOneWidget,
    );
    // Sorular tek kartta, iç kaydırma yok: liste sayfayla kayar.
    final list = tester.widget<ReorderableListView>(
      find.byType(ReorderableListView),
    );
    expect(list.shrinkWrap, isTrue);
    expect(list.physics, isA<NeverScrollableScrollPhysics>());
  });

  testWidgets('YT.F2: salt okunurda ekleme alanı ve not yok', (tester) async {
    await tester.pumpWidget(
      host(Calls(), questions: [q('q1', 'Birinci')], readOnly: true),
    );
    expect(find.text('Yeni bir soru yaz'), findsNothing);
    expect(find.textContaining('Soruldu olarak işaretlediğinde'), findsNothing);
    expect(find.byType(ReorderableListView), findsNothing);
  });
}
