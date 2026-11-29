import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/core/errors/app_failure.dart';
import 'package:yanibasi_app/core/supabase/supabase_providers.dart';
import 'package:yanibasi_app/core/time/clock.dart';
import 'package:yanibasi_app/features/pregnancy/data/pregnancy_repository.dart';
import 'package:yanibasi_app/features/pregnancy/domain/pregnancy.dart';
import 'package:yanibasi_app/features/pregnancy/presentation/pregnancy_edit_screen.dart';
import 'package:yanibasi_app/features/profile/data/profile_repository.dart';

import '../../fake/fake_pregnancy_repository.dart';
import '../../fake/fake_profile_repository.dart';
import '../../helpers/pump_app.dart';

final _today = DateTime(2026, 11, 1);

FakePregnancyRepository existing() => FakePregnancyRepository(
  active: Pregnancy(
    id: 'p1',
    status: PregnancyStatus.active,
    lmpDate: DateTime(2026, 5, 17),
  ),
);

Future<void> pumpEdit(WidgetTester tester, FakePregnancyRepository fake) async {
  tester.view.physicalSize = const Size(400, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpApp(
    const PregnancyEditScreen(),
    overrides: [
      pregnancyRepositoryProvider.overrideWithValue(fake),
      profileRepositoryProvider.overrideWithValue(FakeProfileRepository()),
      currentUserIdProvider.overrideWithValue('user-a'),
      clockProvider.overrideWithValue(FixedClock(_today)),
    ],
  );
  await tester.pumpAndSettle();
}

Future<void> openEndDialog(WidgetTester tester) async {
  await tester.ensureVisible(find.text('Gebelik takibini sonlandır'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Gebelik takibini sonlandır'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('YT9: sonlandırma alt sayfada açılır (PNG 22)', (tester) async {
    await pumpEdit(tester, existing());
    await openEndDialog(tester);
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Doğum gerçekleşti'), findsOneWidget);
    await tester.tap(find.text('Vazgeç'));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsNothing);
  });

  testWidgets('ilk yükleme hatası: sonsuz gösterge değil, mesaj ve Tekrar dene '
      '(BT6.1 B2)', (tester) async {
    final fake = existing()..errorToThrow = const NetworkFailure();
    await pumpEdit(tester, fake);

    expect(find.text(const NetworkFailure().userMessage), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);

    fake.errorToThrow = null;
    await tester.tap(find.text('Tekrar dene'));
    await tester.pumpAndSettle();
    expect(find.text('17 Mayıs 2026'), findsOneWidget);
  });

  testWidgets('mevcut tarih dolu gelir, ad alanı yoktur', (tester) async {
    await pumpEdit(tester, existing());

    expect(find.text('17 Mayıs 2026'), findsOneWidget);
    expect(find.text('Adın'), findsNothing);
    expect(find.text('Kaydet'), findsOneWidget);
  });

  testWidgets('Kaydet aynı tarihle updateDates çağırır', (tester) async {
    final fake = existing();
    await pumpEdit(tester, fake);

    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle();

    expect(fake.updateCalls, 1);
    expect(fake.lastLmpDate, DateTime(2026, 5, 17));
    expect(fake.lastDoctorDueDate, isNull);
    expect(fake.active!.lmpDate, DateTime(2026, 5, 17));
  });

  testWidgets('güncelleme hatasında mesaj görünür, form kalır', (tester) async {
    final fake = existing();
    await pumpEdit(tester, fake);

    fake.errorToThrow = const NetworkFailure();
    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle();

    expect(find.text(const NetworkFailure().userMessage), findsOneWidget);
    expect(find.text('17 Mayıs 2026'), findsOneWidget);
    expect(find.text('Kaydet'), findsOneWidget);
  });

  testWidgets('Doğum gerçekleşti: completed ve bugünün tarihiyle biter', (
    tester,
  ) async {
    final fake = existing();
    await pumpEdit(tester, fake);

    await openEndDialog(tester);
    expect(
      find.text('Gebelik takibini sonlandırmak istiyor musun?'),
      findsOneWidget,
    );
    expect(
      find.text('İstediğin zaman yeni bir takip başlatabilirsin.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Doğum gerçekleşti'));
    await tester.pumpAndSettle();

    expect(fake.endCalls, 1);
    expect(fake.lastEndStatus, PregnancyStatus.completed);
    expect(fake.lastEndedOn, DateTime(2026, 11, 1));
  });

  testWidgets('Takibi sonlandır: ended ile biter', (tester) async {
    final fake = existing();
    await pumpEdit(tester, fake);

    await openEndDialog(tester);
    await tester.tap(find.text('Takibi sonlandır'));
    await tester.pumpAndSettle();

    expect(fake.endCalls, 1);
    expect(fake.lastEndStatus, PregnancyStatus.ended);
  });

  testWidgets('Vazgeç hiçbir şey yapmaz', (tester) async {
    final fake = existing();
    await pumpEdit(tester, fake);

    await openEndDialog(tester);
    await tester.tap(find.text('Vazgeç'));
    await tester.pumpAndSettle();

    expect(fake.endCalls, 0);
    expect(fake.active, isNotNull);
    expect(find.text('Gebelik takibini sonlandır'), findsOneWidget);
  });

  testWidgets('sonlandırma hatasında mesaj görünür', (tester) async {
    final fake = existing();
    await pumpEdit(tester, fake);

    fake.errorToThrow = const NetworkFailure();
    await openEndDialog(tester);
    await tester.tap(find.text('Takibi sonlandır'));
    await tester.pumpAndSettle();

    expect(find.text(const NetworkFailure().userMessage), findsOneWidget);
    expect(fake.active, isNotNull);
  });
}
