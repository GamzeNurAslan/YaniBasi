// #130: gerçek bir veri ekranı, varsayılan Riverpod ayarlarıyla. Önceden
// mesaj ancak otomatik denemeler bitince (~39 sn) görünüyordu.
import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/core/errors/app_failure.dart';
import 'package:yanibasi_app/core/supabase/supabase_providers.dart';
import 'package:yanibasi_app/core/time/clock.dart';
import 'package:yanibasi_app/features/symptoms/data/symptom_repository.dart';
import 'package:yanibasi_app/features/symptoms/presentation/symptoms_screen.dart';

import '../../fake/fake_symptom_repository.dart';
import '../../helpers/pump_app.dart';

void main() {
  testWidgets('ağ yokken mesaj ve Tekrar dene 1 sn içinde; ağ gelince liste', (
    tester,
  ) async {
    final repo = FakeSymptomRepository()..errorToThrow = const NetworkFailure();
    await tester.pumpApp(
      const SymptomsScreen(),
      overrides: [
        symptomRepositoryProvider.overrideWithValue(repo),
        currentUserIdProvider.overrideWithValue('u1'),
        clockProvider.overrideWithValue(FixedClock(DateTime(2026, 11, 27))),
      ],
    );
    await tester.pump(const Duration(seconds: 1));

    expect(find.text(const NetworkFailure().userMessage), findsOneWidget);
    expect(find.text('Tekrar dene'), findsOneWidget);

    repo.errorToThrow = null;
    await tester.tap(find.text('Tekrar dene'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Henüz belirti kaydı eklemedin. Eklemek için + düğmesine dokun.',
      ),
      findsOneWidget,
    );
  });
}
