// W6: randevu detayı ve soruları ekrana bağlı (BT4.4).
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/core/errors/app_failure.dart';
import 'package:yanibasi_app/core/supabase/supabase_providers.dart';
import 'package:yanibasi_app/core/time/clock.dart';
import 'package:yanibasi_app/features/appointments/data/appointment_question_repository.dart';
import 'package:yanibasi_app/features/appointments/data/appointment_repository.dart';
import 'package:yanibasi_app/features/appointments/domain/appointment.dart';
import 'package:yanibasi_app/features/appointments/domain/appointment_question.dart';
import 'package:yanibasi_app/features/appointments/presentation/appointment_detail_screen.dart';
import 'package:yanibasi_app/features/appointments/presentation/appointment_questions_view.dart';

import '../../fake/fake_appointment_question_repository.dart';
import '../../fake/fake_appointment_repository.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/finders.dart';

final _now = DateTime(2026, 11, 10, 9);

Appointment visit({AppointmentStatus status = AppointmentStatus.planned}) =>
    Appointment(
      id: 'a1',
      pregnancyId: 'p1',
      title: 'Ultrason',
      scheduledAt: DateTime(2026, 11, 12, 14),
      status: status,
    );

AppointmentQuestion question(String id, String text, int position) =>
    AppointmentQuestion(
      id: id,
      appointmentId: 'a1',
      question: text,
      isAsked: false,
      position: position,
    );

Future<void> pumpDetail(
  WidgetTester tester, {
  required FakeAppointmentRepository repo,
  FakeAppointmentQuestionRepository? questions,
  String id = 'a1',
  VoidCallback? onEdit,
  VoidCallback? onDeleted,
}) async {
  tester.view.physicalSize = const Size(400, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpApp(
    AppointmentDetailScreen(id: id, onEdit: onEdit, onDeleted: onDeleted),
    overrides: [
      appointmentRepositoryProvider.overrideWithValue(repo),
      appointmentQuestionRepositoryProvider.overrideWithValue(
        questions ?? FakeAppointmentQuestionRepository(),
      ),
      currentUserIdProvider.overrideWithValue('user-a'),
      clockProvider.overrideWithValue(FixedClock(_now)),
    ],
  );
  await tester.pumpAndSettle();
}

List<String> shownQuestions(WidgetTester tester) => tester
    .widget<AppointmentQuestionsView>(find.byType(AppointmentQuestionsView))
    .questions
    .map((q) => q.question)
    .toList();

Future<void> addQuestion(WidgetTester tester, String text) async {
  await tester.enterText(labeledField('Yeni soru'), text);
  await tester.tap(find.widgetWithText(FilledButton, 'Ekle'));
  await tester.pumpAndSettle();
}

Future<void> confirm(WidgetTester tester, String button, String ok) async {
  // YT8: "İptal et" ve "Sil" AppBar'daki "⋮" menüsünde (PNG 18).
  if (button == 'İptal et' || button == 'Sil') {
    await tester.tap(find.byTooltip('Diğer işlemler'));
    await tester.pumpAndSettle();
  }
  await tester.ensureVisible(find.text(button));
  await tester.tap(find.text(button));
  await tester.pumpAndSettle();
  await tester.tap(find.widgetWithText(FilledButton, ok));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('yükleniyor, sonra randevu ve boş soru durumu', (tester) async {
    final repo = FakeAppointmentRepository(items: [visit()])
      ..gate = Completer<void>();
    tester.view.physicalSize = const Size(400, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpApp(
      const AppointmentDetailScreen(id: 'a1'),
      overrides: [
        appointmentRepositoryProvider.overrideWithValue(repo),
        appointmentQuestionRepositoryProvider.overrideWithValue(
          FakeAppointmentQuestionRepository(),
        ),
        currentUserIdProvider.overrideWithValue('user-a'),
        clockProvider.overrideWithValue(FixedClock(_now)),
      ],
    );
    await tester.pump();
    expect(find.bySemanticsLabel('Yükleniyor'), findsOneWidget);

    repo.gate!.complete();
    await tester.pumpAndSettle();
    expect(find.text('Ultrason'), findsOneWidget);
    expect(
      find.text('Doktoruna sormak istediklerini buraya not al.'),
      findsOneWidget,
    );
  });

  testWidgets('randevu yoksa "Bu randevu bulunamadı." (AC-S2)', (tester) async {
    await pumpDetail(tester, repo: FakeAppointmentRepository(), id: 'baskasi');

    expect(find.text('Bu randevu bulunamadı.'), findsOneWidget);
    expect(find.byType(AppointmentQuestionsView), findsNothing);
  });

  testWidgets('yükleme hatası: mesaj ve tekrar dene', (tester) async {
    final repo = FakeAppointmentRepository(items: [visit()])
      ..errorToThrow = const NetworkFailure();
    await pumpDetail(tester, repo: repo);

    expect(find.text(const NetworkFailure().userMessage), findsOneWidget);
    repo.errorToThrow = null;
    await tester.tap(find.text('Tekrar dene'));
    await tester.pumpAndSettle();
    expect(find.text('Ultrason'), findsOneWidget);
  });

  testWidgets('iki soru eklenir, işaretlenir, düzenlenir, silinir (AC-5)', (
    tester,
  ) async {
    final questions = FakeAppointmentQuestionRepository();
    await pumpDetail(
      tester,
      repo: FakeAppointmentRepository(items: [visit()]),
      questions: questions,
    );

    await addQuestion(tester, 'Demir takviyesi?');
    await addQuestion(tester, 'Yürüyüş yapabilir miyim?');
    expect(shownQuestions(tester), [
      'Demir takviyesi?',
      'Yürüyüş yapabilir miyim?',
    ]);
    expect(questions.items.map((q) => q.position), [0, 1]);

    await tester.tap(find.byType(Checkbox).first);
    await tester.pumpAndSettle();
    expect(questions.setAskedCalls, 1);
    expect(tester.widget<Checkbox>(find.byType(Checkbox).first).value, isTrue);

    await tester.tap(find.byTooltip('Soruyu düzenle').first);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('edit_question_field')),
      'Demir ne zaman?',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Kaydet'));
    await tester.pumpAndSettle();
    expect(shownQuestions(tester).first, 'Demir ne zaman?');

    await tester.tap(find.byTooltip('Soruyu sil').last);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Sil'));
    await tester.pumpAndSettle();
    expect(shownQuestions(tester), ['Demir ne zaman?']);
    expect(questions.deleteCalls, 1);
  });

  testWidgets('sıralama hemen görünür, sonra repository ile doğrulanır '
      '(AC-6)', (tester) async {
    final questions = FakeAppointmentQuestionRepository(
      items: [question('q1', 'A', 0), question('q2', 'B', 1)],
    );
    await pumpDetail(
      tester,
      repo: FakeAppointmentRepository(items: [visit()]),
      questions: questions,
    );
    expect(shownQuestions(tester), ['A', 'B']);

    questions.gate = Completer<void>();
    final view = tester.widget<AppointmentQuestionsView>(
      find.byType(AppointmentQuestionsView),
    );
    unawaited(view.onReorder(['q2', 'q1']));
    await tester.pump();
    expect(shownQuestions(tester), ['B', 'A']);

    questions.gate!.complete();
    questions.gate = null;
    await tester.pumpAndSettle();
    expect(questions.lastOrder, ['q2', 'q1']);
    expect(shownQuestions(tester), ['B', 'A']);
    expect(questions.items.firstWhere((q) => q.id == 'q2').position, 0);
  });

  testWidgets('iptal edilmiş randevuda sorular salt okunur (AC-7)', (
    tester,
  ) async {
    await pumpDetail(
      tester,
      repo: FakeAppointmentRepository(
        items: [visit(status: AppointmentStatus.cancelled)],
      ),
      questions: FakeAppointmentQuestionRepository(
        items: [question('q1', 'A', 0)],
      ),
    );

    expect(find.text('İptal edildi'), findsOneWidget);
    expect(find.text('A'), findsOneWidget);
    expect(labeledField('Yeni soru'), findsNothing);
    expect(find.byTooltip('Soruyu sil'), findsNothing);
    expect(tester.widget<Checkbox>(find.byType(Checkbox)).onChanged, isNull);
  });

  testWidgets('tamamlanmış randevuda sorular düzenlenebilir (AC-7)', (
    tester,
  ) async {
    await pumpDetail(
      tester,
      repo: FakeAppointmentRepository(
        items: [visit(status: AppointmentStatus.completed)],
      ),
    );
    expect(labeledField('Yeni soru'), findsOneWidget);
  });

  testWidgets('iptal onaylanınca setStatus, rozet güncellenir (AC-8)', (
    tester,
  ) async {
    final repo = FakeAppointmentRepository(items: [visit()]);
    await pumpDetail(tester, repo: repo);

    await confirm(tester, 'İptal et', 'İptal et');

    expect(repo.setStatusCalls, 1);
    expect(repo.lastStatus, AppointmentStatus.cancelled);
    expect(find.text('İptal edildi'), findsOneWidget);
    expect(labeledField('Yeni soru'), findsNothing);
  });

  testWidgets('silme onaylanınca delete ve onDeleted (AC-8)', (tester) async {
    final repo = FakeAppointmentRepository(items: [visit()]);
    var deleted = 0;
    await pumpDetail(tester, repo: repo, onDeleted: () => deleted++);

    await tester.tap(find.byTooltip('Diğer işlemler'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sil'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Sil'));
    await tester.pumpAndSettle();

    expect(repo.deleteCalls, 1);
    expect(deleted, 1);
  });

  testWidgets('düzenle onEdit çağırır', (tester) async {
    var edits = 0;
    await pumpDetail(
      tester,
      repo: FakeAppointmentRepository(items: [visit()]),
      onEdit: () => edits++,
    );
    await tester.tap(find.byTooltip('Düzenle'));
    expect(edits, 1);
  });

  testWidgets('silme hatası SnackBar, onDeleted yok (AC-9)', (tester) async {
    final repo = FakeAppointmentRepository(items: [visit()]);
    var deleted = 0;
    await pumpDetail(tester, repo: repo, onDeleted: () => deleted++);

    repo.errorToThrow = const UnauthorizedFailure();
    await tester.tap(find.byTooltip('Diğer işlemler'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sil'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Sil'));
    await tester.pumpAndSettle();

    expect(find.text(const UnauthorizedFailure().userMessage), findsOneWidget);
    expect(deleted, 0);
  });

  testWidgets('soru hatası SnackBar, liste yeniden okunur (AC-9)', (
    tester,
  ) async {
    final questions = FakeAppointmentQuestionRepository(
      items: [question('q1', 'A', 0)],
    );
    await pumpDetail(
      tester,
      repo: FakeAppointmentRepository(items: [visit()]),
      questions: questions,
    );
    final listsBefore = questions.listCalls;

    questions.errorToThrow = const NetworkFailure();
    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();

    expect(find.text(const NetworkFailure().userMessage), findsWidgets);
    expect(questions.listCalls, greaterThan(listsBefore));
    expect(find.byType(AppointmentDetailScreen), findsOneWidget);
  });

  testWidgets('cevap notu kaydedilir, yeniden okunur ve temizlenir (AC-6)', (
    tester,
  ) async {
    final questions = FakeAppointmentQuestionRepository(
      items: [question('q1', 'Demir?', 0)],
    );
    await pumpDetail(
      tester,
      repo: FakeAppointmentRepository(
        items: [visit(status: AppointmentStatus.completed)],
      ),
      questions: questions,
    );

    await tester.tap(find.byTooltip('Cevap notu ekle'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('edit_answer_note_field')),
      'Günde bir tablet',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Kaydet'));
    await tester.pumpAndSettle();
    expect(questions.items.single.answerNote, 'Günde bir tablet');
    expect(find.text('Günde bir tablet'), findsOneWidget);

    await tester.tap(find.byTooltip('Cevap notunu düzenle'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('edit_answer_note_field')), '');
    await tester.tap(find.widgetWithText(FilledButton, 'Kaydet'));
    await tester.pumpAndSettle();
    expect(questions.items.single.answerNote, isNull);
    expect(questions.updateAnswerNoteCalls, 2);
  });

  testWidgets('cevap notu kaydı hata verirse SnackBar gösterilir', (
    tester,
  ) async {
    final questions = FakeAppointmentQuestionRepository(
      items: [question('q1', 'Demir?', 0)],
    );
    await pumpDetail(
      tester,
      repo: FakeAppointmentRepository(items: [visit()]),
      questions: questions,
    );
    questions.errorToThrow = const NetworkFailure();
    await tester.tap(find.byTooltip('Cevap notu ekle'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('edit_answer_note_field')),
      'x',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Kaydet'));
    await tester.pumpAndSettle();
    expect(find.text(const NetworkFailure().userMessage), findsWidgets);
  });
}
