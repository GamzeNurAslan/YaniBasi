import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/features/profile/domain/profile.dart';

void main() {
  test('fromJson tüm alanları okur ve rıza zamanını yerel saate çevirir', () {
    final p = Profile.fromJson({
      'id': 'u1',
      'display_name': 'Ayşe',
      'health_data_consent_at': '2026-10-20T09:30:00+00:00',
      'consent_version': '2026-10-v1',
    });
    expect(p.id, 'u1');
    expect(p.displayName, 'Ayşe');
    expect(p.healthDataConsentAt, DateTime.utc(2026, 10, 20, 9, 30).toLocal());
    expect(p.healthDataConsentAt!.isUtc, isFalse);
    expect(p.consentVersion, '2026-10-v1');
  });

  test('fromJson boş alanlarla çalışır', () {
    final p = Profile.fromJson({
      'id': 'u1',
      'display_name': null,
      'health_data_consent_at': null,
      'consent_version': null,
    });
    expect(p.displayName, isNull);
    expect(p.healthDataConsentAt, isNull);
    expect(p.consentVersion, isNull);
  });

  test('hasConsentFor yalnızca damga dolu ve sürüm aynıysa true', () {
    final at = DateTime(2026, 10, 20);
    final given = Profile(
      id: 'u',
      healthDataConsentAt: at,
      consentVersion: 'v1',
    );
    expect(given.hasConsentFor('v1'), isTrue);
    expect(given.hasConsentFor('v2'), isFalse);
    expect(
      const Profile(id: 'u', consentVersion: 'v1').hasConsentFor('v1'),
      isFalse,
    );
    expect(const Profile(id: 'u').hasConsentFor('v1'), isFalse);
  });
}
