// BT7.H2: rıza metni v2 (Health Connect). Eski sürümle onay vermiş hesap
// yeni metni bir kez daha onaylamadan uygulamaya giremez.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/app/redirect.dart';
import 'package:yanibasi_app/app/router.dart';
import 'package:yanibasi_app/core/supabase/supabase_providers.dart';
import 'package:yanibasi_app/features/consent/domain/consent_texts.dart';
import 'package:yanibasi_app/features/profile/data/profile_repository.dart';
import 'package:yanibasi_app/features/profile/domain/profile.dart';
import 'package:yanibasi_app/features/profile/presentation/profile_controller.dart';

import '../../fake/fake_profile_repository.dart';

Future<ConsentGate> _gateFor(String? version) async {
  final container = ProviderContainer(
    overrides: [
      currentUserIdProvider.overrideWithValue('u1'),
      profileRepositoryProvider.overrideWithValue(
        FakeProfileRepository(
          profile: Profile(
            id: 'u1',
            healthDataConsentAt: version == null
                ? null
                : DateTime(2026, 10, 20),
            consentVersion: version,
          ),
        ),
      ),
    ],
  );
  addTearDown(container.dispose);
  final sub = container.listen(consentGateProvider, (_, _) {});
  addTearDown(sub.close);
  await container.read(profileControllerProvider.future);
  return container.read(consentGateProvider);
}

void main() {
  test('sürüm v2', () {
    expect(currentConsentVersion, '2026-12-v2');
  });

  test('v1 ile onay vermiş hesap rıza ekranına yönlenir', () async {
    expect(await _gateFor('2026-10-v1'), ConsentGate.missing);
  });

  test('v2 ile onay vermiş hesap uygulamaya girer', () async {
    expect(await _gateFor(currentConsentVersion), ConsentGate.given);
  });

  test(
    'metin dört türü, başlatma ve seçme koşulunu ve geri alma yolunu söyler',
    () {
      for (final word in [
        'Health Connect',
        'kilo',
        'tansiyon',
        'kan şekeri',
        'nabız',
      ]) {
        expect(consentBody, contains(word), reason: word);
      }
      expect(consentBody, contains('yalnızca sen başlattığında'));
      expect(consentBody, contains('yalnızca seçtiklerin kaydedilir'));
      expect(consentBody, contains('adım, uyku gibi başka veriler okunmaz'));
      expect(consentBody, contains('Ayarlar → Health Connect'));
    },
  );

  test('ekrandaki özet de Health Connect\'i ve dört türü söyler', () {
    final what = consentSummary.first.answer;
    for (final word in [
      'Health Connect',
      'kilo',
      'tansiyon',
      'kan şekeri',
      'nabız',
    ]) {
      expect(what, contains(word), reason: word);
    }
  });

  test('metinde tıbbi yorum ve yasaklı ifade yok', () {
    final lower = consentBody.toLowerCase();
    for (final word in [
      'normal',
      'yüksek',
      'riskli',
      'tehlikeli',
      'yapay zek',
      'akıllı öneri',
    ]) {
      expect(lower, isNot(contains(word)), reason: word);
    }
    expect(consentBody, isNot(contains(RegExp(r'\bAI\b'))));
  });
}
