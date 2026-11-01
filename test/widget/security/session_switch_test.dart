import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/core/supabase/supabase_providers.dart';
import 'package:yanibasi_app/core/time/clock.dart';
import 'package:yanibasi_app/features/content/data/weekly_content_source.dart';
import 'package:yanibasi_app/features/content/domain/weekly_content.dart';
import 'package:yanibasi_app/features/home/presentation/home_screen.dart';
import 'package:yanibasi_app/features/pregnancy/data/pregnancy_repository.dart';
import 'package:yanibasi_app/features/pregnancy/domain/pregnancy.dart';
import 'package:yanibasi_app/features/profile/data/profile_repository.dart';
import 'package:yanibasi_app/features/profile/domain/profile.dart';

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

/// Depo, çağrıldığı andaki kullanıcının satırını döner (RLS'in istemci taklidi).
class _UserScopedPregnancyRepository extends FakePregnancyRepository {
  _UserScopedPregnancyRepository(this._current, this._data);

  final String? Function() _current;
  final Map<String, Pregnancy?> _data;

  @override
  Future<Pregnancy?> fetchActive() async {
    fetchCalls++;
    final id = _current();
    return id == null ? null : _data[id];
  }
}

class _UserScopedProfileRepository extends FakeProfileRepository {
  _UserScopedProfileRepository(this._current, this._data);

  final String? Function() _current;
  final Map<String, Profile> _data;

  @override
  Future<Profile?> fetchMine() async {
    fetchCalls++;
    final id = _current();
    return id == null ? null : _data[id];
  }
}

WeekContent _week(int n) => WeekContent(
  week: n,
  status: ContentStatus.published,
  title: 'Hafta $n başlığı',
  baby: 'Hafta $n bebek metni.',
  mother: 'Anne',
  tips: const [],
  sourceIds: const [],
  writtenBy: 'Test',
);

List<Override> _overrides({required Map<String, Pregnancy?> pregnancies}) {
  final profiles = {
    'user-a': const Profile(id: 'user-a', displayName: 'Ayşe'),
    'user-b': const Profile(id: 'user-b', displayName: 'Zeynep'),
  };
  return [
    currentUserIdProvider.overrideWith((ref) => ref.watch(_testUserProvider)),
    pregnancyRepositoryProvider.overrideWith(
      (ref) => _UserScopedPregnancyRepository(
        () => ref.read(_testUserProvider),
        pregnancies,
      ),
    ),
    profileRepositoryProvider.overrideWith(
      (ref) => _UserScopedProfileRepository(
        () => ref.read(_testUserProvider),
        profiles,
      ),
    ),
    clockProvider.overrideWithValue(FixedClock(DateTime(2026, 11, 1))),
    weeklyContentProvider.overrideWith(
      (ref) async => WeeklyContentFile(
        schemaVersion: 1,
        contentVersion: 'test',
        sources: const [],
        weeks: [_week(13), _week(24)],
      ),
    ),
  ];
}

Pregnancy _lmp(DateTime d) =>
    Pregnancy(id: 'p', status: PregnancyStatus.active, lmpDate: d);

Future<void> _switchTo(WidgetTester tester, String? userId) async {
  final container = ProviderScope.containerOf(
    tester.element(find.byType(HomeScreen)),
  );
  container.read(_testUserProvider.notifier).set(userId);
  await tester.pumpAndSettle();
}

void _expectNothingOfA() {
  expect(find.text('24 hafta 0 gün'), findsNothing);
  expect(find.textContaining('Hafta 24'), findsNothing);
  expect(find.textContaining('Ayşe'), findsNothing);
}

void main() {
  // A: SAT 2026-05-17 → 24 hafta 0 gün. B: SAT 2026-08-02 → 13 hafta 0 gün.
  final aPregnancy = _lmp(DateTime(2026, 5, 17));
  final bPregnancy = _lmp(DateTime(2026, 8, 2));

  Future<void> pumpAsA(
    WidgetTester tester, {
    required Map<String, Pregnancy?> pregnancies,
  }) async {
    await tester.pumpApp(
      const Scaffold(body: HomeScreen()),
      overrides: _overrides(pregnancies: pregnancies),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('W8: A → çıkış → B: B\'nin ekranında A\'nın verisi yok', (
    tester,
  ) async {
    await pumpAsA(
      tester,
      pregnancies: {'user-a': aPregnancy, 'user-b': bPregnancy},
    );
    expect(find.text('24 hafta 0 gün'), findsOneWidget);
    expect(find.text('Merhaba, Ayşe'), findsOneWidget);

    await _switchTo(tester, null);
    _expectNothingOfA();
    expect(find.text('Gebelik bilgilerini ekle'), findsOneWidget);
    expect(find.text('Merhaba'), findsOneWidget);

    await _switchTo(tester, 'user-b');
    _expectNothingOfA();
    expect(find.text('13 hafta 0 gün'), findsOneWidget);
    expect(find.text('Merhaba, Zeynep'), findsOneWidget);
  });

  testWidgets('W8: çıkışsız doğrudan A → B geçişinde A\'nın verisi kalmaz', (
    tester,
  ) async {
    await pumpAsA(
      tester,
      pregnancies: {'user-a': aPregnancy, 'user-b': bPregnancy},
    );
    expect(find.text('24 hafta 0 gün'), findsOneWidget);

    await _switchTo(tester, 'user-b');

    _expectNothingOfA();
    expect(find.text('13 hafta 0 gün'), findsOneWidget);
  });

  testWidgets('W8: B\'nin gebeliği yoksa A\'nın haftası değil boş durum', (
    tester,
  ) async {
    await pumpAsA(tester, pregnancies: {'user-a': aPregnancy});
    expect(find.text('24 hafta 0 gün'), findsOneWidget);

    await _switchTo(tester, null);
    await _switchTo(tester, 'user-b');

    _expectNothingOfA();
    expect(find.text('Gebelik bilgilerini ekle'), findsOneWidget);
    expect(find.text('Merhaba, Zeynep'), findsOneWidget);
  });
}
