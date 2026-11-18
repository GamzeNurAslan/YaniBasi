import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/core/errors/app_failure.dart';
import 'package:yanibasi_app/core/supabase/supabase_providers.dart';
import 'package:yanibasi_app/core/time/clock.dart';
import 'package:yanibasi_app/features/appointments/data/appointment_question_repository.dart';
import 'package:yanibasi_app/features/appointments/data/appointment_repository.dart';
import 'package:yanibasi_app/features/appointments/domain/appointment.dart';
import 'package:yanibasi_app/features/appointments/domain/appointment_question.dart';
import 'package:yanibasi_app/features/measurements/data/measurement_repository.dart';
import 'package:yanibasi_app/features/measurements/domain/measurement.dart';
import 'package:yanibasi_app/features/measurements/domain/measurement_type.dart';
import 'package:yanibasi_app/features/pregnancy/data/pregnancy_repository.dart';
import 'package:yanibasi_app/features/pregnancy/domain/pregnancy.dart';
import 'package:yanibasi_app/features/profile/data/profile_repository.dart';
import 'package:yanibasi_app/features/profile/domain/profile.dart';
import 'package:yanibasi_app/features/report/domain/report_data.dart';
import 'package:yanibasi_app/features/report/presentation/report_provider.dart';

import '../../fake/fake_appointment_question_repository.dart';
import '../../fake/fake_appointment_repository.dart';
import '../../fake/fake_measurement_repository.dart';
import '../../fake/fake_pregnancy_repository.dart';
import '../../fake/fake_profile_repository.dart';

final _now = DateTime(2026, 11, 17, 10);
final _from = DateTime(2026, 11, 1);
final _to = DateTime(2026, 11, 30, 23, 59, 59);

ReportOptions options({
  Set<MeasurementType>? types,
  bool appointments = true,
  bool questions = true,
}) => ReportOptions(
  from: _from,
  to: _to,
  types: types ?? MeasurementType.values.toSet(),
  includeAppointments: appointments,
  includeQuestions: questions,
);

Measurement weight(String id, DateTime at) => Measurement(
  id: id,
  pregnancyId: 'p1',
  type: MeasurementType.weight,
  measuredAt: at,
  weightKg: 65,
);

Measurement pulse(String id, DateTime at) => Measurement(
  id: id,
  pregnancyId: 'p1',
  type: MeasurementType.pulse,
  measuredAt: at,
  pulseBpm: 80,
);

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

AppointmentQuestion question(String id, String appointmentId) =>
    AppointmentQuestion(
      id: id,
      appointmentId: appointmentId,
      question: 'Soru $id',
      isAsked: false,
      position: 0,
    );

final userProvider = NotifierProvider<_User, String?>(_User.new);

class _User extends Notifier<String?> {
  @override
  String? build() => 'user-a';

  void set(String? id) => state = id;
}

class Fakes {
  Fakes({
    List<Measurement> measurements = const [],
    List<Appointment> appointments = const [],
    List<AppointmentQuestion> questions = const [],
    Pregnancy? pregnancy,
    bool noPregnancy = false,
  }) : measurementRepo = FakeMeasurementRepository(items: measurements),
       appointmentRepo = FakeAppointmentRepository(items: appointments),
       questionRepo = FakeAppointmentQuestionRepository(items: questions),
       pregnancyRepo = FakePregnancyRepository(
         active: noPregnancy
             ? null
             : pregnancy ??
                   Pregnancy(
                     id: 'p1',
                     status: PregnancyStatus.active,
                     lmpDate: DateTime(2026, 5, 17),
                   ),
       ),
       profileRepo = FakeProfileRepository(
         profile: const Profile(id: 'user-a', displayName: 'Ayşe'),
       );

  final FakeMeasurementRepository measurementRepo;
  final FakeAppointmentRepository appointmentRepo;
  final FakeAppointmentQuestionRepository questionRepo;
  final FakePregnancyRepository pregnancyRepo;
  final FakeProfileRepository profileRepo;

  ProviderContainer container() {
    final c = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        measurementRepositoryProvider.overrideWithValue(measurementRepo),
        appointmentRepositoryProvider.overrideWithValue(appointmentRepo),
        appointmentQuestionRepositoryProvider.overrideWithValue(questionRepo),
        pregnancyRepositoryProvider.overrideWithValue(pregnancyRepo),
        profileRepositoryProvider.overrideWithValue(profileRepo),
        currentUserIdProvider.overrideWith((ref) => ref.watch(userProvider)),
        clockProvider.overrideWithValue(FixedClock(_now)),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }
}

Future<ReportData> read(ProviderContainer c, ReportOptions o) {
  c.listen(reportDataProvider(o), (_, _) {});
  return c.read(reportDataProvider(o).future);
}

void main() {
  test('bütün seçenekler: ölçüm 1, randevu 1, soru randevu başına 1; '
      'iptal randevu için soru sorgusu yok (AC-2–AC-4)', () async {
    final f = Fakes(
      measurements: [
        weight('m1', DateTime(2026, 11, 5, 8)),
        pulse('m2', DateTime(2026, 11, 3, 8)),
        weight('m-eski', DateTime(2026, 10, 20, 8)),
      ],
      appointments: [
        appt('a2', DateTime(2026, 11, 20, 14)),
        appt('a1', DateTime(2026, 11, 10, 9)),
        appt(
          'a3',
          DateTime(2026, 11, 12, 9),
          status: AppointmentStatus.cancelled,
        ),
        appt('a-disari', DateTime(2026, 12, 2, 9)),
      ],
      questions: [question('q1', 'a1'), question('q2', 'a2')],
    );
    final data = await read(f.container(), options());

    expect(f.measurementRepo.listCalls, 1);
    expect(f.measurementRepo.lastType, isNull);
    expect(f.measurementRepo.lastFrom, _from);
    expect(f.measurementRepo.lastTo, _to);
    expect(f.measurementRepo.lastLimit, 500);
    expect(f.appointmentRepo.listInRangeCalls, 1);
    expect(f.appointmentRepo.lastFrom, _from);
    expect(f.appointmentRepo.lastTo, _to);
    expect(f.questionRepo.listCalls, 2);

    expect(data.measurements.map((m) => m.id), ['m2', 'm1']);
    expect(data.appointments.map((e) => e.appointment.id), ['a1', 'a2']);
    expect(data.appointments.first.questions.single.id, 'q1');
    expect(data.isEmpty, isFalse);
  });

  test('tek tür seçiliyse tür sorguya gider (AC-2)', () async {
    final f = Fakes(
      measurements: [
        weight('m1', DateTime(2026, 11, 5, 8)),
        pulse('m2', DateTime(2026, 11, 3, 8)),
      ],
    );
    final data = await read(
      f.container(),
      options(types: {MeasurementType.weight}),
    );

    expect(f.measurementRepo.lastType, MeasurementType.weight);
    expect(data.measurements.map((m) => m.id), ['m1']);
  });

  test('hiç tür yoksa ölçüm sorgusu yapılmaz (AC-2)', () async {
    final f = Fakes(measurements: [weight('m1', DateTime(2026, 11, 5, 8))]);
    final data = await read(f.container(), options(types: {}));

    expect(f.measurementRepo.listCalls, 0);
    expect(data.measurements, isEmpty);
  });

  test('randevular kapalı: randevu ve soru sorgusu yok (AC-3)', () async {
    final f = Fakes(
      appointments: [appt('a1', DateTime(2026, 11, 10, 9))],
      questions: [question('q1', 'a1')],
    );
    final data = await read(f.container(), options(appointments: false));

    expect(f.appointmentRepo.listInRangeCalls, 0);
    expect(f.questionRepo.listCalls, 0);
    expect(data.appointments, isEmpty);
  });

  test('sorular kapalı: soru sorgusu yok, randevu var (AC-4)', () async {
    final f = Fakes(
      appointments: [appt('a1', DateTime(2026, 11, 10, 9))],
      questions: [question('q1', 'a1')],
    );
    final data = await read(f.container(), options(questions: false));

    expect(f.questionRepo.listCalls, 0);
    expect(data.appointments.single.questions, isEmpty);
  });

  test('ad profilden, gebelik özeti bugüne göre; generatedAt saatten '
      '(AC-5, AC-6)', () async {
    final data = await read(Fakes().container(), options());

    expect(data.displayName, 'Ayşe');
    expect(data.generatedAt, _now);
    // SAT 17 Mayıs → 17 Kasım: 184 gün = 26 hafta 2 gün.
    expect(data.pregnancy!.weeks, 26);
    expect(data.pregnancy!.days, 2);
    expect(data.isEmpty, isTrue);
  });

  test(
    'aktif gebelik yoksa pregnancy null, rapor yine oluşur (AC-5)',
    () async {
      final data = await read(Fakes(noPregnancy: true).container(), options());
      expect(data.pregnancy, isNull);
    },
  );

  test('sorgu hatası AsyncError olur (AC-7)', () async {
    final f = Fakes();
    f.measurementRepo.errorToThrow = const NetworkFailure();
    final c = f.container();

    await expectLater(read(c, options()), throwsA(isA<NetworkFailure>()));
    expect(c.read(reportDataProvider(options())).hasError, isTrue);
  });

  test('soru sorgusu hatası da AsyncError olur (AC-7)', () async {
    final f = Fakes(appointments: [appt('a1', DateTime(2026, 11, 10, 9))]);
    f.questionRepo.errorToThrow = const UnauthorizedFailure();

    await expectLater(
      read(f.container(), options()),
      throwsA(isA<UnauthorizedFailure>()),
    );
  });

  test('aynı seçenek aynı örnek; farklı seçenek yeni sorgu (AC-8)', () async {
    final f = Fakes();
    final c = f.container();

    await read(c, options());
    await read(c, options());
    expect(f.measurementRepo.listCalls, 1);

    await read(c, options(types: {MeasurementType.pulse}));
    expect(f.measurementRepo.listCalls, 2);
  });

  test('kullanıcı değişince yeniden okunur, A verisi kalmaz (AC-1)', () async {
    final f = Fakes(measurements: [weight('m1', DateTime(2026, 11, 5, 8))]);
    final c = f.container();
    expect((await read(c, options())).measurements, hasLength(1));

    f.measurementRepo.items.clear();
    c.read(userProvider.notifier).set('user-b');

    final data = await c.read(reportDataProvider(options()).future);
    expect(data.measurements, isEmpty);
    expect(f.measurementRepo.listCalls, 2);
  });
}
