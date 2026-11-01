import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/core/errors/app_failure.dart';
import 'package:yanibasi_app/core/supabase/supabase_providers.dart';
import 'package:yanibasi_app/core/time/clock.dart';
import 'package:yanibasi_app/features/appointments/data/appointment_question_repository.dart';
import 'package:yanibasi_app/features/appointments/data/appointment_repository.dart';
import 'package:yanibasi_app/features/appointments/domain/appointment.dart';
import 'package:yanibasi_app/features/appointments/domain/appointment_question.dart';
import 'package:yanibasi_app/features/appointments/presentation/appointments_providers.dart';

import '../../fake/fake_appointment_question_repository.dart';
import '../../fake/fake_appointment_repository.dart';

final _now = DateTime(2026, 11, 10, 9);

Appointment appt(
  String id,
  DateTime at, {
  AppointmentStatus status = AppointmentStatus.planned,
}) => Appointment(
  id: id,
  pregnancyId: 'p1',
  title: 'Kontrol $id',
  scheduledAt: at,
  status: status,
);

final userProvider = NotifierProvider<_User, String?>(_User.new);

class _User extends Notifier<String?> {
  @override
  String? build() => 'user-a';

  void set(String? id) => state = id;
}

ProviderContainer containerWith(
  FakeAppointmentRepository repo, {
  FakeAppointmentQuestionRepository? questions,
}) {
  final container = ProviderContainer(
    retry: (_, _) => null,
    overrides: [
      appointmentRepositoryProvider.overrideWithValue(repo),
      appointmentQuestionRepositoryProvider.overrideWithValue(
        questions ?? FakeAppointmentQuestionRepository(),
      ),
      currentUserIdProvider.overrideWith((ref) => ref.watch(userProvider)),
      clockProvider.overrideWithValue(FixedClock(_now)),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  final past1 = appt('a1', DateTime(2026, 10, 1, 10));
  final past2 = appt('a2', DateTime(2026, 11, 5, 14));
  final soon = appt('a3', DateTime(2026, 11, 12, 14));
  final later = appt('a4', DateTime(2026, 12, 3, 11));

  group('yaklaşan ve geçmiş (AC-10)', () {
    test('now clockProvider\'dan; yaklaşan artan, geçmiş azalan', () async {
      final repo = FakeAppointmentRepository(
        items: [later, past1, soon, past2],
      );
      final c = containerWith(repo);
      c.listen(upcomingAppointmentsProvider, (_, _) {});
      c.listen(pastAppointmentsProvider, (_, _) {});

      final upcoming = await c.read(upcomingAppointmentsProvider.future);
      final past = await c.read(pastAppointmentsProvider.future);

      expect(repo.lastNow, _now);
      expect(upcoming.map((a) => a.id), ['a3', 'a4']);
      expect(past.map((a) => a.id), ['a2', 'a1']);
      expect(repo.listPastCalls, 1);
      expect(repo.lastLimit, 50);
    });

    test('tam şimdiki randevu yaklaşandır (>= now)', () async {
      final repo = FakeAppointmentRepository(items: [appt('a5', _now)]);
      final c = containerWith(repo);
      c.listen(upcomingAppointmentsProvider, (_, _) {});

      final upcoming = await c.read(upcomingAppointmentsProvider.future);
      expect(upcoming.single.id, 'a5');
    });

    test('hata AsyncError olur, kullanıcı mesajı korunur', () async {
      final repo = FakeAppointmentRepository()
        ..errorToThrow = const NetworkFailure();
      final c = containerWith(repo);
      c.listen(upcomingAppointmentsProvider, (_, _) {});

      await expectLater(
        c.read(upcomingAppointmentsProvider.future),
        throwsA(isA<NetworkFailure>()),
      );
      expect(c.read(upcomingAppointmentsProvider).hasError, isTrue);
    });
  });

  group('nextAppointmentProvider (AC-10)', () {
    test('ilk planned yaklaşan randevu', () async {
      final c = containerWith(FakeAppointmentRepository(items: [later, soon]));
      c.listen(nextAppointmentProvider, (_, _) {});

      expect((await c.read(nextAppointmentProvider.future))?.id, 'a3');
    });

    test('iptal ve tamamlanan atlanır', () async {
      final c = containerWith(
        FakeAppointmentRepository(
          items: [
            appt('a3', soon.scheduledAt, status: AppointmentStatus.cancelled),
            appt(
              'a6',
              DateTime(2026, 11, 20, 9),
              status: AppointmentStatus.completed,
            ),
            later,
          ],
        ),
      );
      c.listen(nextAppointmentProvider, (_, _) {});

      expect((await c.read(nextAppointmentProvider.future))?.id, 'a4');
    });

    test('yaklaşan yoksa null (geçmiş sayılmaz)', () async {
      final c = containerWith(FakeAppointmentRepository(items: [past1]));
      c.listen(nextAppointmentProvider, (_, _) {});

      expect(await c.read(nextAppointmentProvider.future), isNull);
    });
  });

  group('tek randevu ve sorular (AC-11)', () {
    test('appointmentProvider fetch(id) çağırır; yoksa null', () async {
      final repo = FakeAppointmentRepository(items: [soon]);
      final c = containerWith(repo);
      c.listen(appointmentProvider('a3'), (_, _) {});
      c.listen(appointmentProvider('yok'), (_, _) {});

      expect(
        (await c.read(appointmentProvider('a3').future))?.title,
        'Kontrol a3',
      );
      expect(await c.read(appointmentProvider('yok').future), isNull);
      expect(repo.lastId, 'yok');
    });

    test('appointmentQuestionsProvider yalnızca o randevunun sorularını, '
        'position sırasıyla döndürür', () async {
      final questions = FakeAppointmentQuestionRepository(
        items: const [
          AppointmentQuestion(
            id: 'q2',
            appointmentId: 'a3',
            question: 'İkinci',
            isAsked: false,
            position: 1,
          ),
          AppointmentQuestion(
            id: 'q9',
            appointmentId: 'a4',
            question: 'Başka randevu',
            isAsked: false,
            position: 0,
          ),
          AppointmentQuestion(
            id: 'q1',
            appointmentId: 'a3',
            question: 'Birinci',
            isAsked: true,
            position: 0,
          ),
        ],
      );
      final c = containerWith(
        FakeAppointmentRepository(),
        questions: questions,
      );
      c.listen(appointmentQuestionsProvider('a3'), (_, _) {});

      final list = await c.read(appointmentQuestionsProvider('a3').future);
      expect(list.map((q) => q.id), ['q1', 'q2']);
      expect(questions.lastAppointmentId, 'a3');
    });

    test('soru yükleme hatası AsyncError olur', () async {
      final questions = FakeAppointmentQuestionRepository()
        ..errorToThrow = const UnauthorizedFailure();
      final c = containerWith(
        FakeAppointmentRepository(),
        questions: questions,
      );
      c.listen(appointmentQuestionsProvider('a3'), (_, _) {});

      await expectLater(
        c.read(appointmentQuestionsProvider('a3').future),
        throwsA(isA<UnauthorizedFailure>()),
      );
    });
  });

  group('kullanıcı değişimi (AC-9)', () {
    test('kullanıcı değişince sağlayıcılar yeniden okur', () async {
      final repo = FakeAppointmentRepository(items: [soon, past2]);
      final questions = FakeAppointmentQuestionRepository();
      final c = containerWith(repo, questions: questions);
      c.listen(upcomingAppointmentsProvider, (_, _) {});
      c.listen(pastAppointmentsProvider, (_, _) {});
      c.listen(appointmentProvider('a3'), (_, _) {});
      c.listen(appointmentQuestionsProvider('a3'), (_, _) {});
      c.listen(nextAppointmentProvider, (_, _) {});

      await c.read(nextAppointmentProvider.future);
      await c.read(pastAppointmentsProvider.future);
      await c.read(appointmentProvider('a3').future);
      await c.read(appointmentQuestionsProvider('a3').future);
      expect(repo.listUpcomingCalls, 1);

      // B kullanıcısının verisi yok: A'nın listesi kalmamalı.
      repo.items.clear();
      c.read(userProvider.notifier).set('user-b');

      expect(await c.read(upcomingAppointmentsProvider.future), isEmpty);
      expect(await c.read(pastAppointmentsProvider.future), isEmpty);
      expect(await c.read(nextAppointmentProvider.future), isNull);
      expect(await c.read(appointmentProvider('a3').future), isNull);
      await c.read(appointmentQuestionsProvider('a3').future);
      expect(repo.listUpcomingCalls, 2);
      expect(repo.listPastCalls, 2);
      expect(repo.fetchCalls, 2);
      expect(questions.listCalls, 2);
    });
  });
}
