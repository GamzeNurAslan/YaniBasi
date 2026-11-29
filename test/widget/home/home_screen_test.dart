import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/core/errors/app_failure.dart';
import 'package:yanibasi_app/core/supabase/supabase_providers.dart';
import 'package:yanibasi_app/core/time/clock.dart';
import 'package:yanibasi_app/features/appointments/domain/appointment.dart';
import 'package:yanibasi_app/features/appointments/presentation/appointments_providers.dart';
import 'package:yanibasi_app/features/checklist/presentation/checklist_providers.dart';
import 'package:yanibasi_app/features/content/data/weekly_content_source.dart';
import 'package:yanibasi_app/features/content/domain/weekly_content.dart';
import 'package:yanibasi_app/features/content/domain/disclaimers.dart';
import 'package:yanibasi_app/features/content/presentation/emergency_call_button.dart';
import 'package:yanibasi_app/features/home/presentation/home_screen.dart';
import 'package:yanibasi_app/features/pregnancy/data/pregnancy_repository.dart';
import 'package:yanibasi_app/features/pregnancy/domain/pregnancy.dart';
import 'package:yanibasi_app/features/profile/data/profile_repository.dart';
import 'package:yanibasi_app/features/profile/domain/profile.dart';

import '../../fake/fake_pregnancy_repository.dart';
import '../../fake/fake_profile_repository.dart';
import '../../helpers/pump_app.dart';

WeeklyContentFile contentFile({
  ContentStatus status24 = ContentStatus.published,
}) {
  WeekContent week(int n, ContentStatus status) => WeekContent(
    week: n,
    status: status,
    title: 'Hafta $n başlığı',
    baby: 'Hafta $n bebek metni.',
    mother: 'Anne',
    tips: const [],
    sourceIds: const [],
    writtenBy: 'Test',
  );

  return WeeklyContentFile(
    schemaVersion: 1,
    contentVersion: 'test',
    sources: const [],
    weeks: [week(24, status24), week(13, ContentStatus.published)],
  );
}

List<Override> homeOverrides(
  FakePregnancyRepository fake, {
  FakeProfileRepository? profiles,
  Object? contentError,
  Object? appointmentError,
  Object? checklistError,
  WeeklyContentFile? file,
  Appointment? appointment,
  ({int done, int total}) checklistProgress = (done: 0, total: 30),
}) {
  return [
    pregnancyRepositoryProvider.overrideWithValue(fake),
    profileRepositoryProvider.overrideWithValue(
      profiles ?? FakeProfileRepository(),
    ),
    currentUserIdProvider.overrideWithValue('user-a'),
    clockProvider.overrideWithValue(FixedClock(DateTime(2026, 11, 1))),
    weeklyContentProvider.overrideWith((ref) async {
      if (contentError != null) throw contentError;
      return file ?? contentFile();
    }),
    nextAppointmentProvider.overrideWith((ref) async {
      if (appointmentError != null) throw appointmentError;
      return appointment;
    }),
    checklistProgressProvider.overrideWith((ref) async {
      if (checklistError != null) throw checklistError;
      return checklistProgress;
    }),
  ];
}

Future<void> pumpHome(
  WidgetTester tester,
  FakePregnancyRepository fake, {
  FakeProfileRepository? profiles,
  Object? contentError,
  Object? appointmentError,
  Object? checklistError,
  WeeklyContentFile? file,
  Appointment? appointment,
  ({int done, int total}) checklistProgress = (done: 0, total: 30),
}) {
  return tester.pumpApp(
    const Scaffold(body: HomeScreen()),
    overrides: homeOverrides(
      fake,
      profiles: profiles,
      contentError: contentError,
      appointmentError: appointmentError,
      checklistError: checklistError,
      file: file,
      appointment: appointment,
      checklistProgress: checklistProgress,
    ),
  );
}

Pregnancy lmp(DateTime d) =>
    Pregnancy(id: 'p1', status: PregnancyStatus.active, lmpDate: d);

Appointment testAppointment() => Appointment(
  id: 'appointment-1',
  pregnancyId: 'p1',
  title: 'Doktor kontrolü',
  scheduledAt: DateTime(2026, 11, 12, 14),
  status: AppointmentStatus.planned,
);

void main() {
  testWidgets('yükleniyor durumunda gösterge görünür', (tester) async {
    final fake = FakePregnancyRepository()..gate = Completer<void>();
    await pumpHome(tester, fake);
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.textContaining('hafta'), findsNothing);
  });

  testWidgets('hata durumunda tekrar dene görünür ve çalışır', (tester) async {
    final fake = FakePregnancyRepository()
      ..errorToThrow = const NetworkFailure();
    await pumpHome(tester, fake);
    await tester.pumpAndSettle();

    expect(find.text('Tekrar dene'), findsOneWidget);

    fake
      ..errorToThrow = null
      ..active = lmp(DateTime(2026, 5, 17));
    await tester.tap(find.text('Tekrar dene'));
    await tester.pumpAndSettle();

    expect(find.textContaining('24 hafta'), findsOneWidget);
  });

  testWidgets('veri: SAT 2026-05-17 → 24 hafta 0 gün, 2. trimester', (
    tester,
  ) async {
    final fake = FakePregnancyRepository(active: lmp(DateTime(2026, 5, 17)));
    await pumpHome(
      tester,
      fake,
      profiles: FakeProfileRepository(
        profile: const Profile(id: 'user-a', displayName: 'Ayşe'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('24 hafta 0 gün'), findsOneWidget);
    expect(find.text('2. trimester'), findsOneWidget);
    // Haftalık içerik kartı zaten o haftaya gider; aynı yere ikinci düğme yok.
    expect(find.text('Bu haftayı oku'), findsNothing);
    expect(find.text('Takvim'), findsOneWidget);
    expect(find.text('Merhaba, Ayşe'), findsOneWidget);
  });

  testWidgets('değer tarihten hesaplanır: başka SAT başka hafta', (
    tester,
  ) async {
    final fake = FakePregnancyRepository(active: lmp(DateTime(2026, 8, 2)));
    await pumpHome(tester, fake);
    await tester.pumpAndSettle();

    expect(find.text('13 hafta 0 gün'), findsOneWidget);
    expect(find.text('1. trimester'), findsOneWidget);
    expect(find.text('24 hafta 0 gün'), findsNothing);
  });

  testWidgets('haftalık içerik kartı gebelik haftasının içeriğini gösterir', (
    tester,
  ) async {
    final fake = FakePregnancyRepository(active: lmp(DateTime(2026, 5, 17)));
    await pumpHome(tester, fake);
    await tester.pumpAndSettle();

    expect(find.textContaining('24 hafta 0 gün'), findsOneWidget);
    expect(find.text('Hafta 24 başlığı'), findsOneWidget);
    expect(find.text('Hafta 24 bebek metni.'), findsOneWidget);
    expect(find.text('Hafta 13 başlığı'), findsNothing);
  });

  testWidgets('taslak içerik gösterilmez, hazırlanıyor yazar', (tester) async {
    final fake = FakePregnancyRepository(active: lmp(DateTime(2026, 5, 17)));
    await pumpHome(
      tester,
      fake,
      file: contentFile(status24: ContentStatus.draft),
    );
    await tester.pumpAndSettle();

    expect(find.text('24. hafta için içerik hazırlanıyor.'), findsOneWidget);
    expect(find.text('Hafta 24 başlığı'), findsNothing);
  });

  testWidgets(
    'içerik yüklenemezse yalnızca o kartta hata, gebelik kartı kalır',
    (tester) async {
      final fake = FakePregnancyRepository(active: lmp(DateTime(2026, 5, 17)));
      await pumpHome(tester, fake, contentError: const NetworkFailure());
      await tester.pumpAndSettle();

      expect(find.text('Tekrar dene'), findsOneWidget);
      expect(find.textContaining('24 hafta 0 gün'), findsOneWidget);
    },
  );

  testWidgets('gebelik yokken içerik kartı gösterilmez', (tester) async {
    await pumpHome(tester, FakePregnancyRepository());
    await tester.pumpAndSettle();

    expect(find.textContaining('hazırlanıyor'), findsNothing);
    expect(find.text('Devamını oku'), findsNothing);
  });

  testWidgets('Devamını oku aynı haftanın detay ekranını açar', (tester) async {
    final fake = FakePregnancyRepository(active: lmp(DateTime(2026, 5, 17)));
    await tester.pumpRouterApp(overrides: homeOverrides(fake));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Devamını oku'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Devamını oku'));
    await tester.pumpAndSettle();

    expect(find.text('Haftalık içerik'), findsOneWidget);
    expect(find.textContaining('24'), findsWidgets);
  });

  testWidgets('yaklaşan randevu ve checklist ilerlemesi gösterilir', (
    tester,
  ) async {
    final fake = FakePregnancyRepository(active: lmp(DateTime(2026, 5, 17)));
    await pumpHome(
      tester,
      fake,
      appointment: testAppointment(),
      checklistProgress: (done: 12, total: 30),
    );
    await tester.pumpAndSettle();

    expect(find.text('Yaklaşan randevun'), findsOneWidget);
    expect(find.text('Doktor kontrolü'), findsOneWidget);
    expect(find.text('12 Kasım 2026 · 14:00'), findsOneWidget);
    expect(find.text('Hastane çantası: 12/30'), findsOneWidget);
  });

  testWidgets('randevu yoksa ekleme çağrısı görünür', (tester) async {
    final fake = FakePregnancyRepository(active: lmp(DateTime(2026, 5, 17)));
    await pumpHome(tester, fake);
    await tester.pumpAndSettle();

    expect(find.text('Yaklaşan randevun yok'), findsOneWidget);
    expect(find.text('Randevu ekle'), findsOneWidget);
  });

  testWidgets('randevu hatasında diğer kartlar görünür', (tester) async {
    final fake = FakePregnancyRepository(active: lmp(DateTime(2026, 5, 17)));
    await pumpHome(
      tester,
      fake,
      appointmentError: const NetworkFailure(),
      checklistProgress: (done: 12, total: 30),
    );
    await tester.pumpAndSettle();

    expect(find.text('Tekrar dene'), findsOneWidget);
    expect(find.textContaining('24 hafta 0 gün'), findsOneWidget);
    expect(find.text('Hastane çantası: 12/30'), findsOneWidget);
  });

  testWidgets(
    'yardım kartı tehlike işaretleri ekranını açar; 112 butonu var (M7.5)',
    (tester) async {
      final fake = FakePregnancyRepository(active: lmp(DateTime(2026, 5, 17)));
      await tester.pumpRouterApp(overrides: homeOverrides(fake));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text(EmergencyCallButton.label));
      await tester.pumpAndSettle();
      expect(find.text(EmergencyCallButton.label), findsOneWidget);

      await tester.ensureVisible(find.text('Ne zaman hemen yardım almalısın?'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ne zaman hemen yardım almalısın?'));
      await tester.pumpAndSettle();

      expect(find.text(Disclaimers.emergencyCall), findsOneWidget);
    },
  );
}
