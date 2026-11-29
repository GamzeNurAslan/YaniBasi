import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/app/config_error_app.dart';
import 'package:yanibasi_app/core/supabase/supabase_providers.dart';
import 'package:yanibasi_app/core/time/clock.dart';
import 'package:yanibasi_app/features/appointments/data/appointment_repository.dart';

import 'package:yanibasi_app/features/tools/presentation/tools_screen.dart';

import '../../fake/fake_appointment_repository.dart';

import '../../helpers/pump_app.dart';

void main() {
  testWidgets('uygulama kabuğu ve beş sekme görünür', (tester) async {
    await tester.pumpRouterApp(
      session: SessionStatus.signedIn,
      overrides: [
        appointmentRepositoryProvider.overrideWithValue(
          FakeAppointmentRepository(),
        ),
        currentUserIdProvider.overrideWithValue('user-a'),
        clockProvider.overrideWithValue(FixedClock(DateTime(2026, 11, 1))),
      ],
    );

    await tester.pumpAndSettle();

    expect(find.text('Ana sayfa'), findsWidgets);
    expect(find.text('Takip'), findsOneWidget);
    expect(find.text('Araçlar'), findsWidgets);
    expect(find.byType(NavigationDestination), findsNWidgets(5));
    expect(find.text('Randevular'), findsOneWidget);
    expect(find.text('Profil'), findsOneWidget);

    // Randevular sekmesi BT4.4'te gerçek ekrana bağlandı.
    await tester.tap(find.text('Randevular'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Henüz randevu eklemedin. İlk randevunu eklemek için + düğmesine dokun.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('Araçlar sekmesi araçlar ekranını açar, eski yol yok', (
    tester,
  ) async {
    await tester.pumpRouterApp(
      session: SessionStatus.signedIn,
      overrides: [
        appointmentRepositoryProvider.overrideWithValue(
          FakeAppointmentRepository(),
        ),
        currentUserIdProvider.overrideWithValue('user-a'),
        clockProvider.overrideWithValue(FixedClock(DateTime(2026, 11, 1))),
      ],
    );
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Araçlar'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ToolsScreen), findsOneWidget);
  });

  testWidgets('yapılandırma hatası ekranı görünür', (tester) async {
    await tester.pumpApp(
      const ConfigErrorApp(problems: ['SUPABASE_URL eksik']),
    );

    expect(find.text('Yapılandırma eksik'), findsOneWidget);
    expect(find.text('• SUPABASE_URL eksik'), findsOneWidget);
  });
}
