// BT7.H3: Health Connect gizlilik ekranı. Oturumsuz da açılır, dört türü
// sayar, küçük ekranda ve büyük yazıyla taşmaz.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/app/redirect.dart';
import 'package:yanibasi_app/core/supabase/supabase_providers.dart';
import 'package:yanibasi_app/features/health_import/domain/health_connect_privacy.dart';
import 'package:yanibasi_app/features/health_import/presentation/health_connect_privacy_view.dart';

import '../../helpers/pump_app.dart';

void main() {
  test('her oturum, rıza ve gebelik durumunda yönlendirme yapılmaz', () {
    for (final session in SessionStatus.values) {
      for (final consent in ConsentGate.values) {
        for (final pregnancy in PregnancyGate.values) {
          expect(
            redirectFor(
              location: HealthConnectPrivacy.route,
              session: session,
              consent: consent,
              pregnancy: pregnancy,
            ),
            isNull,
            reason: '$session $consent $pregnancy',
          );
        }
      }
    }
  });

  test('metin dört türü sayar, nabız serisinin aktarılmadığını söyler', () {
    final text = HealthConnectPrivacy.sections
        .map((s) => '${s.$1} ${s.$2}')
        .join(' ');
    for (final word in ['kilo', 'tansiyon', 'kan şekeri', 'nabız']) {
      expect(text.toLowerCase(), contains(word), reason: word);
    }
    expect(text, contains('Adım, uyku'));
    expect(text, contains('sürekli nabız takibi aktarılmaz'));
    expect(text, contains('Ayarlar → Health Connect'));
    final lower = text.toLowerCase();
    for (final word in ['normal', 'yüksek', 'riskli', 'yapay zek']) {
      expect(lower, isNot(contains(word)), reason: word);
    }
  });

  testWidgets(
    'oturum yokken Health Connect bağlantısıyla açılır; Kapat girişe götürür',
    (tester) async {
      await tester.pumpRouterApp(
        initialLocation: HealthConnectPrivacy.route,
        session: SessionStatus.signedOut,
      );
      await tester.pumpAndSettle();

      expect(find.text(HealthConnectPrivacy.title), findsOneWidget);
      expect(find.text('Ne okunur?'), findsOneWidget);

      await tester.tap(find.byTooltip('Kapat'));
      await tester.pumpAndSettle();
      expect(find.text(HealthConnectPrivacy.title), findsNothing);
      expect(find.text('Hoş geldin'), findsOneWidget);
    },
  );

  testWidgets('360×640 ve 1.3 yazı ölçeğinde taşma yok', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(360, 640),
            textScaler: TextScaler.linear(1.3),
          ),
          child: const Scaffold(body: HealthConnectPrivacyView()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.drag(find.byType(Scrollable), const Offset(0, -2000));
    await tester.pumpAndSettle();
    expect(find.text(HealthConnectPrivacy.studentNote), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
