import 'dart:async';

import 'package:yanibasi_app/features/profile/data/profile_repository.dart';
import 'package:yanibasi_app/features/profile/domain/profile.dart';

class FakeProfileRepository implements ProfileRepository {
  FakeProfileRepository({this.profile});

  Profile? profile;

  int fetchCalls = 0;
  int updateNameCalls = 0;
  int recordConsentCalls = 0;
  int withdrawCalls = 0;

  Object? errorToThrow;
  Completer<void>? gate;

  String? lastName;
  String? lastConsentVersion;
  DateTime? lastConsentAt;

  Future<void> _run() async {
    final bekle = gate;
    if (bekle != null) await bekle.future;
    final hata = errorToThrow;
    if (hata != null) throw hata;
  }

  @override
  Future<Profile?> fetchMine() async {
    fetchCalls++;
    await _run();
    return profile;
  }

  @override
  Future<void> updateDisplayName(String name) async {
    updateNameCalls++;
    lastName = name.trim();
    await _run();
    final p = profile;
    if (p != null) {
      profile = Profile(
        id: p.id,
        displayName: lastName,
        healthDataConsentAt: p.healthDataConsentAt,
        consentVersion: p.consentVersion,
      );
    }
  }

  @override
  Future<void> recordConsent({
    required String version,
    required DateTime at,
  }) async {
    recordConsentCalls++;
    lastConsentVersion = version;
    lastConsentAt = at;
    await _run();
    final p = profile;
    if (p != null) {
      profile = Profile(
        id: p.id,
        displayName: p.displayName,
        healthDataConsentAt: at,
        consentVersion: version,
      );
    }
  }

  @override
  Future<void> withdrawConsent() async {
    withdrawCalls++;
    await _run();
    final p = profile;
    if (p != null) {
      profile = Profile(id: p.id, displayName: p.displayName);
    }
  }
}
