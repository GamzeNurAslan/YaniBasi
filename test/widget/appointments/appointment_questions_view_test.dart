import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/app/theme.dart';
import 'package:yanibasi_app/features/appointments/domain/appointment_question.dart';
import 'package:yanibasi_app/features/appointments/presentation/appointment_questions_view.dart';

AppointmentQuestion q(String id, String text, {bool asked = false}) =>
    AppointmentQuestion(
      id: id,
      appointmentId: 'a1',
      question: text,
      isAsked: asked,
      position: 0,
    );

class Calls {
  final added = <String>[];
  final edited = <(String, String)>[];
  final toggled = <(String, bool)>[];
  final reordered = <List<String>>[];
  final deleted = <String>[];
}

Widget host(
  Calls calls, {
  List<AppointmentQuestion> questions = const [],
  bool readOnly = false,
}) {
  return MaterialApp(
    theme: buildAppTheme(),
    home: MediaQuery(
      data: const MediaQueryData(
        size: Size(360, 800),
        textScaler: TextScaler.linear(1.3),
      ),
      child: Scaffold(
        body: AppointmentQuestionsView(
          questions: questions,
          readOnly: readOnly,
          onAdd: (t) async => calls.added.add(t),
          onEditText: (id, t) async => calls.edited.add((id, t)),
          onToggleAsked: (id, v) async => calls.toggled.add((id, v)),
          onReorder: (ids) async => calls.reordered.add(ids),
          onDelete: (id) async => calls.deleted.add(id),
        ),
      ),
    ),
  );
}

void main() {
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
      const Offset(0, 300),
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
}
