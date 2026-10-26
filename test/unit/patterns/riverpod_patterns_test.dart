import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:yanibasi_app/core/supabase/supabase_providers.dart';

abstract interface class _DemoRepository {
  Future<List<String>> fetch(String id);
}

class _FakeDemoRepository implements _DemoRepository {
  _FakeDemoRepository({this.values = const ['demo'], this.errorToThrow});

  final List<String> values;
  final Object? errorToThrow;

  int fetchCalls = 0;
  String? lastId;

  @override
  Future<List<String>> fetch(String id) async {
    fetchCalls++;
    lastId = id;

    if (errorToThrow != null) {
      throw errorToThrow!;
    }

    return values;
  }
}

final _demoRepositoryProvider = Provider<_DemoRepository>(
  (ref) => _FakeDemoRepository(),
);

class _DemoController extends AsyncNotifier<List<String>> {
  @override
  Future<List<String>> build() {
    ref.watch(currentUserIdProvider);
    return ref.watch(_demoRepositoryProvider).fetch('active');
  }

  Future<void> reload() async {
    final repository = ref.read(_demoRepositoryProvider);
    state = const AsyncLoading();

    final next = await AsyncValue.guard(() => repository.fetch('reload'));

    if (!ref.mounted) return;

    state = next;
  }
}

final _demoControllerProvider =
    AsyncNotifierProvider<_DemoController, List<String>>(_DemoController.new);

final _demoFamilyProvider = FutureProvider.autoDispose
    .family<List<String>, String>((ref, id) {
      ref.watch(currentUserIdProvider);
      return ref.watch(_demoRepositoryProvider).fetch(id);
    });

class _QuestionsController extends AsyncNotifier<List<String>> {
  _QuestionsController(this.questionId);

  final String questionId;

  @override
  Future<List<String>> build() {
    ref.watch(currentUserIdProvider);
    return ref.watch(_demoRepositoryProvider).fetch(questionId);
  }
}

final _questionsProvider = AsyncNotifierProvider.autoDispose
    .family<_QuestionsController, List<String>, String>(
      _QuestionsController.new,
    );

class _UserIdSource extends Notifier<String?> {
  @override
  String? build() => 'user-a';

  void setUser(String? id) {
    state = id;
  }
}

final _userIdSourceProvider = NotifierProvider<_UserIdSource, String?>(
  _UserIdSource.new,
);

void main() {
  test('Provider ve AsyncNotifier veri döndürür', () async {
    final fake = _FakeDemoRepository(values: ['bir', 'iki']);

    final container = ProviderContainer(
      overrides: [
        _demoRepositoryProvider.overrideWithValue(fake),
        currentUserIdProvider.overrideWithValue('user-a'),
      ],
    );
    addTearDown(container.dispose);

    final result = await container.read(_demoControllerProvider.future);

    expect(result, ['bir', 'iki']);
    expect(fake.fetchCalls, 1);
    expect(fake.lastId, 'active');
  });

  test('repository hatası AsyncError durumuna dönüşür', () async {
    final error = StateError('demo error');
    final fake = _FakeDemoRepository(errorToThrow: error);

    final container = ProviderContainer(
      overrides: [
        _demoRepositoryProvider.overrideWithValue(fake),
        currentUserIdProvider.overrideWithValue('user-a'),
      ],
    );
    addTearDown(container.dispose);

    await expectLater(
      container.read(_demoControllerProvider.future),
      throwsA(same(error)),
    );

    expect(
      container.read(_demoControllerProvider),
      isA<AsyncError<List<String>>>(),
    );
  });

  test('family ve kurucu argümanı repository katmanına iletir', () async {
    final fake = _FakeDemoRepository();

    final container = ProviderContainer(
      overrides: [
        _demoRepositoryProvider.overrideWithValue(fake),
        currentUserIdProvider.overrideWithValue('user-a'),
      ],
    );
    addTearDown(container.dispose);

    final result = await container.read(
      _demoFamilyProvider('appointment-42').future,
    );

    expect(result, ['demo']);
    expect(fake.lastId, 'appointment-42');

    final questionsResult = await container.read(
      _questionsProvider('question-42').future,
    );

    expect(questionsResult, ['demo']);
    expect(fake.lastId, 'question-42');
  });

  test('kullanıcı değişince AsyncNotifier yeniden çalışır', () async {
    final fake = _FakeDemoRepository();

    final container = ProviderContainer(
      overrides: [
        _demoRepositoryProvider.overrideWithValue(fake),
        currentUserIdProvider.overrideWith(
          (ref) => ref.watch(_userIdSourceProvider),
        ),
      ],
    );
    addTearDown(container.dispose);

    await container.read(_demoControllerProvider.future);
    expect(fake.fetchCalls, 1);

    container.read(_userIdSourceProvider.notifier).setUser('user-b');

    await container.read(_demoControllerProvider.future);

    expect(fake.fetchCalls, 2);
  });
}
