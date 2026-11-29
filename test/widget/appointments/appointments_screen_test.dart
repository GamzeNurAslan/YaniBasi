import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/core/errors/app_failure.dart';
import 'package:yanibasi_app/core/supabase/supabase_providers.dart';
import 'package:yanibasi_app/core/time/clock.dart';
import 'package:yanibasi_app/features/appointments/data/appointment_repository.dart';
import 'package:yanibasi_app/features/appointments/domain/appointment.dart';
import 'package:yanibasi_app/features/appointments/presentation/appointment_actions_controller.dart';
import 'package:yanibasi_app/features/appointments/presentation/appointments_screen.dart';

import '../../fake/fake_appointment_repository.dart';
import '../../helpers/pump_app.dart';

final _now = DateTime(2026, 11, 10, 9);

Appointment appt(String id, String title, DateTime at) => Appointment(
  id: id,
  pregnancyId: 'p1',
  title: title,
  scheduledAt: at,
  status: AppointmentStatus.planned,
);

Future<void> pumpList(
  WidgetTester tester,
  FakeAppointmentRepository repo, {
  VoidCallback? onAdd,
  void Function(String id)? onOpen,
  bool settle = true,
}) async {
  tester.view.physicalSize = const Size(400, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpApp(
    AppointmentsScreen(onAdd: onAdd, onOpen: onOpen),
    overrides: [
      appointmentRepositoryProvider.overrideWithValue(repo),
      currentUserIdProvider.overrideWithValue('user-a'),
      clockProvider.overrideWithValue(FixedClock(_now)),
    ],
  );
  if (settle) await tester.pumpAndSettle();
}

void main() {
  testWidgets('yükleniyor göstergesi (AC-1)', (tester) async {
    final repo = FakeAppointmentRepository()..gate = Completer<void>();
    await pumpList(tester, repo, settle: false);
    await tester.pump();

    expect(find.bySemanticsLabel('Yükleniyor'), findsOneWidget);

    repo.gate!.complete();
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Henüz randevu eklemedin. İlk randevunu eklemek için + düğmesine dokun.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('hata: kullanıcı mesajı ve tekrar dene (AC-1)', (tester) async {
    final repo = FakeAppointmentRepository()
      ..errorToThrow = const NetworkFailure();
    await pumpList(tester, repo);

    expect(find.text(const NetworkFailure().userMessage), findsOneWidget);

    repo.errorToThrow = null;
    await tester.tap(find.text('Tekrar dene'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Henüz randevu eklemedin. İlk randevunu eklemek için + düğmesine dokun.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('boş durumda ekle onAdd çağırır (AC-1)', (tester) async {
    var added = 0;
    await pumpList(tester, FakeAppointmentRepository(), onAdd: () => added++);

    await tester.tap(find.widgetWithText(TextButton, 'Randevu ekle'));
    expect(added, 1);
  });

  testWidgets('yaklaşan ve geçmiş bölümleri; karta dokununca onOpen(id) '
      '(AC-1)', (tester) async {
    final opened = <String>[];
    await pumpList(
      tester,
      FakeAppointmentRepository(
        items: [
          appt('a1', 'Eski kontrol', DateTime(2026, 10, 1, 10)),
          appt('a2', 'Ultrason', DateTime(2026, 11, 12, 14)),
        ],
      ),
      onOpen: opened.add,
    );

    // YT8: bölümlü kontrol sayıyla (PNG 17).
    expect(find.text('Yaklaşan 1'), findsOneWidget);
    expect(find.text('Geçmiş 1'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Ultrason')).dy,
      lessThan(tester.getTopLeft(find.text('Eski kontrol')).dy),
    );

    await tester.tap(find.text('Ultrason'));
    expect(opened, ['a2']);
  });

  testWidgets('kayıttan sonra liste yeniden okunur (AC-10)', (tester) async {
    final repo = FakeAppointmentRepository();
    await pumpList(tester, repo);
    expect(
      find.text(
        'Henüz randevu eklemedin. İlk randevunu eklemek için + düğmesine dokun.',
      ),
      findsOneWidget,
    );

    final container = ProviderScope.containerOf(
      tester.element(find.byType(AppointmentsScreen)),
    );
    await container
        .read(appointmentActionsControllerProvider.notifier)
        .save(
          input: AppointmentInput(
            pregnancyId: 'p1',
            title: 'Yeni kontrol',
            scheduledAt: DateTime(2026, 11, 20, 10),
          ),
        );
    await tester.pumpAndSettle();

    expect(find.text('Yeni kontrol'), findsOneWidget);
    expect(repo.listUpcomingCalls, 2);
  });
}
