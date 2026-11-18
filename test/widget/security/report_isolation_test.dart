import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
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
import 'package:yanibasi_app/features/report/presentation/report_preview_screen.dart';

import '../../fake/fake_appointment_question_repository.dart';
import '../../fake/fake_appointment_repository.dart';
import '../../fake/fake_measurement_repository.dart';
import '../../fake/fake_pregnancy_repository.dart';
import '../../fake/fake_profile_repository.dart';
import '../../helpers/pump_app.dart';

/// Testte "şu an oturumdaki kullanıcı".
class _TestUser extends Notifier<String?> {
  @override
  String? build() => 'user-a';

  void set(String? id) => state = id;
}

final _testUserProvider = NotifierProvider<_TestUser, String?>(_TestUser.new);

final _options = ReportOptions(
  from: DateTime(2026, 11, 1),
  to: DateTime(2026, 11, 18, 23, 59, 59, 999),
  types: MeasurementType.values.toSet(),
  includeAppointments: true,
  includeQuestions: true,
);

Pregnancy _pregnancy(String id) => Pregnancy(
  id: id,
  status: PregnancyStatus.active,
  lmpDate: DateTime(2026, 5, 17),
);

/// Her depo, oturumdaki kullanıcıya göre yalnızca onun satırlarını döner
/// (RLS'in istemci tarafı taklidi; gerçek RLS pgTAP'ta sınanır).
List<Override> _overrides() {
  T perUser<T>(Ref ref, Map<String, T> byUser, T empty) =>
      byUser[ref.watch(_testUserProvider)] ?? empty;

  final measurements = {
    'user-a': FakeMeasurementRepository(
      items: [
        Measurement(
          id: 'ma',
          pregnancyId: 'pa',
          type: MeasurementType.weight,
          measuredAt: DateTime(2026, 11, 10, 8),
          weightKg: 71.5,
        ),
      ],
    ),
    'user-b': FakeMeasurementRepository(
      items: [
        Measurement(
          id: 'mb',
          pregnancyId: 'pb',
          type: MeasurementType.weight,
          measuredAt: DateTime(2026, 11, 11, 8),
          weightKg: 58.2,
        ),
      ],
    ),
  };
  final appointments = {
    'user-a': FakeAppointmentRepository(
      items: [
        Appointment(
          id: 'aa',
          pregnancyId: 'pa',
          title: 'Ultrason A',
          scheduledAt: DateTime(2026, 11, 12, 14),
          status: AppointmentStatus.planned,
        ),
      ],
    ),
  };
  final questions = {
    'user-a': FakeAppointmentQuestionRepository(
      items: const [
        AppointmentQuestion(
          id: 'qa',
          appointmentId: 'aa',
          question: 'Sorum A',
          isAsked: false,
          position: 0,
        ),
      ],
    ),
  };
  final profiles = {
    'user-a': FakeProfileRepository(
      profile: const Profile(id: 'user-a', displayName: 'Ayşe'),
    ),
    'user-b': FakeProfileRepository(
      profile: const Profile(id: 'user-b', displayName: 'Zeynep'),
    ),
  };
  final pregnancies = {
    'user-a': FakePregnancyRepository(active: _pregnancy('pa')),
    'user-b': FakePregnancyRepository(active: _pregnancy('pb')),
  };

  return [
    currentUserIdProvider.overrideWith((ref) => ref.watch(_testUserProvider)),
    measurementRepositoryProvider.overrideWith(
      (ref) => perUser(ref, measurements, FakeMeasurementRepository()),
    ),
    appointmentRepositoryProvider.overrideWith(
      (ref) => perUser(ref, appointments, FakeAppointmentRepository()),
    ),
    appointmentQuestionRepositoryProvider.overrideWith(
      (ref) => perUser(ref, questions, FakeAppointmentQuestionRepository()),
    ),
    profileRepositoryProvider.overrideWith(
      (ref) => perUser(ref, profiles, FakeProfileRepository()),
    ),
    pregnancyRepositoryProvider.overrideWith(
      (ref) => perUser(ref, pregnancies, FakePregnancyRepository()),
    ),
    clockProvider.overrideWithValue(FixedClock(DateTime(2026, 11, 18, 10))),
  ];
}

Future<void> _switchTo(WidgetTester tester, String? userId) async {
  final container = ProviderScope.containerOf(
    tester.element(find.byType(ReportPreviewScreen)),
  );
  container.read(_testUserProvider.notifier).set(userId);
  await tester.pumpAndSettle();
}

void _expectNothingOfA() {
  expect(find.textContaining('71.5'), findsNothing);
  expect(find.textContaining('Ultrason A'), findsNothing);
  expect(find.textContaining('Sorum A'), findsNothing);
  expect(find.textContaining('Ayşe'), findsNothing);
}

void main() {
  Future<void> pumpAsA(WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 2000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpApp(
      ReportPreviewScreen(options: _options),
      overrides: _overrides(),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('A: önizlemede A\'nın ölçümü, randevusu, sorusu ve adı var', (
    tester,
  ) async {
    await pumpAsA(tester);

    expect(find.textContaining('71.5'), findsOneWidget);
    expect(find.textContaining('Ultrason A'), findsOneWidget);
    expect(find.textContaining('Sorum A'), findsOneWidget);
    expect(find.textContaining('Ayşe'), findsOneWidget);
  });

  testWidgets('A → B: B\'nin önizlemesinde A\'nın hiçbir değeri yok', (
    tester,
  ) async {
    await pumpAsA(tester);
    expect(find.textContaining('71.5'), findsOneWidget);

    await _switchTo(tester, 'user-b');

    _expectNothingOfA();
    expect(find.textContaining('58.2'), findsOneWidget);
    expect(find.textContaining('Zeynep'), findsOneWidget);
  });

  testWidgets('A → çıkış → B: araya giren oturumsuzlukta da A\'dan iz yok', (
    tester,
  ) async {
    await pumpAsA(tester);

    await _switchTo(tester, null);
    _expectNothingOfA();

    await _switchTo(tester, 'user-b');
    _expectNothingOfA();
    expect(find.textContaining('58.2'), findsOneWidget);
  });
}
