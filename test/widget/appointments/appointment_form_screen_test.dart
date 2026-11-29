import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/core/errors/app_failure.dart';
import 'package:yanibasi_app/core/supabase/supabase_providers.dart';
import 'package:yanibasi_app/core/time/clock.dart';
import 'package:yanibasi_app/features/appointments/data/appointment_repository.dart';
import 'package:yanibasi_app/features/appointments/data/reminder_scheduler.dart';
import 'package:yanibasi_app/features/appointments/domain/appointment.dart';
import 'package:yanibasi_app/features/appointments/presentation/appointment_form_screen.dart';
import 'package:yanibasi_app/features/pregnancy/data/pregnancy_repository.dart';
import 'package:yanibasi_app/features/pregnancy/domain/pregnancy.dart';

import '../../fake/fake_appointment_repository.dart';
import '../../fake/fake_reminder_scheduler.dart';
import '../../fake/fake_pregnancy_repository.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/finders.dart';

final _now = DateTime(2026, 11, 10, 9);

Appointment cancelledVisit() => Appointment(
  id: 'a1',
  pregnancyId: 'p-eski',
  title: 'Kontrol',
  scheduledAt: DateTime(2026, 11, 12, 14),
  status: AppointmentStatus.cancelled,
  doctorName: 'Dr. Deneme',
  reminderOffsetMinutes: 60,
);

Finder field(String label) => labeledField(label);

Future<void> pumpForm(
  WidgetTester tester,
  FakeAppointmentRepository repo, {
  String? id,
  void Function(String id)? onSaved,
  Pregnancy? pregnancy,
  FakeReminderScheduler? scheduler,
}) async {
  tester.view.physicalSize = const Size(400, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpApp(
    AppointmentFormScreen(id: id, onSaved: onSaved),
    overrides: [
      appointmentRepositoryProvider.overrideWithValue(repo),
      pregnancyRepositoryProvider.overrideWithValue(
        FakePregnancyRepository(
          active:
              pregnancy ??
              Pregnancy(
                id: 'p1',
                status: PregnancyStatus.active,
                lmpDate: DateTime(2026, 5, 17),
              ),
        ),
      ),
      reminderSchedulerProvider.overrideWithValue(
        scheduler ?? FakeReminderScheduler(),
      ),
      currentUserIdProvider.overrideWithValue('user-a'),
      clockProvider.overrideWithValue(FixedClock(_now)),
    ],
  );
  await tester.pumpAndSettle();
}

Future<void> save(WidgetTester tester) async {
  await tester.ensureVisible(find.text('Kaydet'));
  await tester.tap(find.text('Kaydet'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('yeni kayıt: aktif gebeliğe create, onSaved(yeni id) (AC-2)', (
    tester,
  ) async {
    final repo = FakeAppointmentRepository();
    final saved = <String>[];
    await pumpForm(tester, repo, onSaved: saved.add);

    expect(find.text('Randevu ekle'), findsOneWidget);
    await tester.enterText(field('Başlık'), '  Ultrason  ');
    await save(tester);

    expect(repo.createCalls, 1);
    expect(repo.lastInput!.pregnancyId, 'p1');
    expect(repo.lastInput!.title, 'Ultrason');
    expect(repo.lastInput!.status, AppointmentStatus.planned);
    expect(saved, ['a1']);
  });

  testWidgets(
    'hatırlatma seçili, izin kapalı: bilgi görünür, kayıt durur (AC-5)',
    (tester) async {
      final repo = FakeAppointmentRepository(items: [cancelledVisit()]);
      final scheduler = FakeReminderScheduler()..permissionResult = false;
      final saved = <String>[];
      await pumpForm(
        tester,
        repo,
        id: 'a1',
        onSaved: saved.add,
        scheduler: scheduler,
      );

      await save(tester);

      expect(
        find.text('Bildirim izni kapalı, hatırlatma gönderilemez.'),
        findsOneWidget,
      );
      expect(repo.updateCalls, 1);
      expect(saved, ['a1']);
    },
  );

  testWidgets('hatırlatma seçili, izin açık: bilgi görünmez (AC-6)', (
    tester,
  ) async {
    final repo = FakeAppointmentRepository(items: [cancelledVisit()]);
    await pumpForm(tester, repo, id: 'a1');

    await save(tester);

    expect(
      find.text('Bildirim izni kapalı, hatırlatma gönderilemez.'),
      findsNothing,
    );
    expect(repo.updateCalls, 1);
  });

  testWidgets('boş başlık: istek gitmez', (tester) async {
    final repo = FakeAppointmentRepository();
    await pumpForm(tester, repo);

    await save(tester);
    expect(repo.createCalls, 0);
  });

  testWidgets('DB reddederse kullanıcı mesajı, form kalır (AC-4)', (
    tester,
  ) async {
    final repo = FakeAppointmentRepository()
      ..errorToThrow = const ValidationFailure();
    final saved = <String>[];
    await pumpForm(tester, repo, onSaved: saved.add);

    await tester.enterText(field('Başlık'), 'Ultrason');
    await save(tester);

    expect(find.text(const ValidationFailure().userMessage), findsOneWidget);
    // YT8: "Ultrason" hazır başlık çipinde de var; alanın içeriğine bak.
    expect(
      tester
          .widget<EditableText>(
            find.descendant(
              of: field('Başlık'),
              matching: find.byType(EditableText),
            ),
          )
          .controller
          .text,
      'Ultrason',
    );
    expect(saved, isEmpty);
  });

  testWidgets('düzenleme: dolu gelir, durum korunur, update (AC-3)', (
    tester,
  ) async {
    final repo = FakeAppointmentRepository(items: [cancelledVisit()]);
    final saved = <String>[];
    await pumpForm(tester, repo, id: 'a1', onSaved: saved.add);

    expect(find.text('Randevuyu düzenle'), findsOneWidget);
    expect(find.text('Dr. Deneme'), findsOneWidget);
    await tester.enterText(field('Başlık'), 'Kontrol 2');
    await save(tester);

    expect(repo.updateCalls, 1);
    expect(repo.lastId, 'a1');
    final input = repo.lastInput!;
    expect(input.title, 'Kontrol 2');
    expect(input.pregnancyId, 'p-eski');
    expect(input.status, AppointmentStatus.cancelled);
    expect(input.scheduledAt, DateTime(2026, 11, 12, 14));
    expect(input.reminderOffsetMinutes, 60);
    expect(saved, ['a1']);
  });

  testWidgets('düzenleme: kayıt yoksa "Bu randevu bulunamadı." (AC-3, AC-S2)', (
    tester,
  ) async {
    await pumpForm(tester, FakeAppointmentRepository(), id: 'baskasi');

    expect(find.text('Bu randevu bulunamadı.'), findsOneWidget);
    expect(find.text('Kaydet'), findsNothing);
  });
}
