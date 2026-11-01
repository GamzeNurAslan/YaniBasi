// Fake'ler BT4.3 ekran testlerinde gerçek repository yerine geçer; davranışları
// gerçek istek denemesinde görülenle aynı olmalı (AC-1, AC-3–AC-7).
import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/core/errors/app_failure.dart';
import 'package:yanibasi_app/features/appointments/domain/appointment.dart';

import '../../fake/fake_appointment_question_repository.dart';
import '../../fake/fake_appointment_repository.dart';

void main() {
  group('FakeAppointmentRepository', () {
    final input = AppointmentInput(
      pregnancyId: 'p1',
      title: 'Kontrol',
      scheduledAt: DateTime(2026, 11, 12, 14),
    );

    test('create id döndürür; 14:00 yerel 14:00 okunur (AC-1, AC-3)', () async {
      final repo = FakeAppointmentRepository();
      final id = await repo.create(input);
      final a = await repo.fetch(id);

      expect(a!.scheduledAt, DateTime(2026, 11, 12, 14));
      expect(a.scheduledAt.isUtc, isFalse);
      expect(a.pregnancyId, 'p1');
      expect(a.status, AppointmentStatus.planned);
    });

    test('setStatus yalnızca durumu değiştirir', () async {
      final repo = FakeAppointmentRepository();
      final id = await repo.create(input);
      await repo.setStatus(id: id, status: AppointmentStatus.cancelled);

      final a = await repo.fetch(id);
      expect(a!.status, AppointmentStatus.cancelled);
      expect(a.title, 'Kontrol');
    });

    test(
      'olmayan kayıt: update/setStatus/delete UnauthorizedFailure (AC-4)',
      () async {
        final repo = FakeAppointmentRepository();
        expect(
          () => repo.update(id: 'yok', input: input),
          throwsA(isA<UnauthorizedFailure>()),
        );
        expect(
          () => repo.setStatus(id: 'yok', status: AppointmentStatus.completed),
          throwsA(isA<UnauthorizedFailure>()),
        );
        expect(() => repo.delete('yok'), throwsA(isA<UnauthorizedFailure>()));
      },
    );
  });

  group('FakeAppointmentQuestionRepository', () {
    test('add position = en büyük + 1, ilk 0 (AC-5)', () async {
      final repo = FakeAppointmentQuestionRepository();
      await repo.add(appointmentId: 'a1', question: 'Bir');
      await repo.add(appointmentId: 'a1', question: 'İki');
      await repo.add(appointmentId: 'a2', question: 'Başka');

      final list = await repo.list('a1');
      expect(list.map((q) => q.position), [0, 1]);
      expect((await repo.list('a2')).single.position, 0);
    });

    test('reorder sonrası list yeni sırada (AC-6)', () async {
      final repo = FakeAppointmentQuestionRepository();
      for (final q in ['A', 'B', 'C']) {
        await repo.add(appointmentId: 'a1', question: q);
      }
      final ids = (await repo.list('a1')).map((q) => q.id).toList();

      await repo.reorder([ids[2], ids[0], ids[1]]);

      final list = await repo.list('a1');
      expect(list.map((q) => q.question), ['C', 'A', 'B']);
      expect(list.map((q) => q.position), [0, 1, 2]);
    });

    test(
      'updateText, updateAnswerNote(null), setAsked tek kolon (AC-7)',
      () async {
        final repo = FakeAppointmentQuestionRepository();
        await repo.add(appointmentId: 'a1', question: 'Eski');
        final id = (await repo.list('a1')).single.id;

        await repo.updateAnswerNote(id: id, answerNote: 'Not');
        await repo.setAsked(id: id, isAsked: true);
        await repo.updateText(id: id, question: 'Yeni');
        var q = (await repo.list('a1')).single;
        expect(
          (q.question, q.answerNote, q.isAsked, q.position),
          ('Yeni', 'Not', true, 0),
        );

        await repo.updateAnswerNote(id: id, answerNote: null);
        q = (await repo.list('a1')).single;
        expect(q.answerNote, isNull);
        expect(q.isAsked, isTrue);
      },
    );

    test('olmayan soru UnauthorizedFailure (AC-4)', () async {
      final repo = FakeAppointmentQuestionRepository();
      expect(
        () => repo.setAsked(id: 'yok', isAsked: true),
        throwsA(isA<UnauthorizedFailure>()),
      );
      expect(() => repo.delete('yok'), throwsA(isA<UnauthorizedFailure>()));
    });
  });
}
