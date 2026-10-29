import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/core/supabase/supabase_providers.dart';
import 'package:yanibasi_app/features/auth/data/auth_repository.dart';
import 'package:yanibasi_app/features/pregnancy/data/pregnancy_repository.dart';
import 'package:yanibasi_app/features/pregnancy/domain/pregnancy.dart';
import 'package:yanibasi_app/features/pregnancy/presentation/pregnancy_edit_screen.dart';
import 'package:yanibasi_app/features/profile/data/profile_repository.dart';
import 'package:yanibasi_app/features/profile/domain/profile.dart';

import '../../fake/fake_auth_repository.dart';
import '../../fake/fake_pregnancy_repository.dart';
import '../../fake/fake_profile_repository.dart';
import '../../helpers/pump_app.dart';

Future<void> pumpProfileRoute(
  WidgetTester tester,
  FakeProfileRepository profiles,
) async {
  tester.view.physicalSize = const Size(400, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpRouterApp(
    initialLocation: '/profil',
    overrides: [
      profileRepositoryProvider.overrideWithValue(profiles),
      authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
      pregnancyRepositoryProvider.overrideWithValue(
        FakePregnancyRepository(
          active: Pregnancy(
            id: 'p1',
            status: PregnancyStatus.active,
            lmpDate: DateTime(2026, 5, 17),
          ),
        ),
      ),
      currentUserIdProvider.overrideWithValue('u1'),
    ],
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('/profil: ad kaydı repository\'ye ulaşır ve yeni ad görünür', (
    tester,
  ) async {
    final profiles = FakeProfileRepository(
      profile: const Profile(id: 'u1', displayName: 'Ayşe'),
    );
    await pumpProfileRoute(tester, profiles);

    await tester.tap(find.byTooltip('Adı düzenle'));
    await tester.pump();
    await tester.enterText(find.byType(TextFormField), 'Zeynep');
    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle();

    expect(profiles.updateNameCalls, 1);
    expect(profiles.lastName, 'Zeynep');
    expect(find.text('Zeynep'), findsOneWidget);
  });

  testWidgets('/profil: gebelik düzenleme bağlantısı /profil/gebelik açar', (
    tester,
  ) async {
    await pumpProfileRoute(
      tester,
      FakeProfileRepository(
        profile: const Profile(id: 'u1', displayName: 'Ayşe'),
      ),
    );

    await tester.tap(find.text('Gebelik bilgilerini düzenle'));
    await tester.pumpAndSettle();

    expect(find.byType(PregnancyEditScreen), findsOneWidget);
  });
}
