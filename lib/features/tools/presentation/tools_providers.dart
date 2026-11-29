import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/dates/calendar_date.dart';
import '../../../core/storage/local_store.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../../../core/time/clock.dart';
import '../domain/contraction_timer.dart';
import '../domain/kick_counter.dart';
import '../domain/local_models.dart';

/// Araçların cihazda tuttuğu veriler. Kullanıcıya özel anahtarla yazılır
/// (`userKey`); sunucuya gitmez, loglanmaz.
String _key(Ref ref, String name) =>
    userKey(ref.watch(currentUserIdProvider), name);

String todayKey(Clock clock) => CalendarDate.format(clock.today());

class EmergencyContactController extends AsyncNotifier<EmergencyContact?> {
  @override
  FutureOr<EmergencyContact?> build() async {
    final raw = await ref.read(localStoreProvider).read(_key(ref, 'contact'));
    return EmergencyContact.tryFromJson(raw);
  }

  Future<void> save(EmergencyContact contact) async {
    final key = _key(ref, 'contact');
    await ref.read(localStoreProvider).write(key, contact.toJsonString());
    state = AsyncData(contact);
  }

  Future<void> clear() async {
    await ref.read(localStoreProvider).remove(_key(ref, 'contact'));
    state = const AsyncData(null);
  }
}

final emergencyContactProvider =
    AsyncNotifierProvider<EmergencyContactController, EmergencyContact?>(
      EmergencyContactController.new,
    );

class BirthPlanController extends AsyncNotifier<BirthPlan> {
  @override
  FutureOr<BirthPlan> build() async => BirthPlan.fromJsonString(
    await ref.read(localStoreProvider).read(_key(ref, 'birth_plan')),
  );

  Future<void> _set(BirthPlan plan) async {
    await ref
        .read(localStoreProvider)
        .write(_key(ref, 'birth_plan'), plan.toJsonString());
    state = AsyncData(plan);
  }

  Future<void> choose(String key, String? option) async =>
      _set((state.value ?? const BirthPlan()).choose(key, option));

  Future<void> setNote(String note) async =>
      _set((state.value ?? const BirthPlan()).withNote(note));

  Future<void> setIncludeInReport(bool value) async =>
      _set((state.value ?? const BirthPlan()).withIncludeInReport(value));
}

final birthPlanProvider = AsyncNotifierProvider<BirthPlanController, BirthPlan>(
  BirthPlanController.new,
);

class WaterController extends AsyncNotifier<WaterState> {
  @override
  FutureOr<WaterState> build() async => WaterState.fromJsonString(
    await ref.read(localStoreProvider).read(_key(ref, 'water')),
  );

  Future<void> _set(WaterState value) async {
    await ref
        .read(localStoreProvider)
        .write(_key(ref, 'water'), value.toJsonString());
    state = AsyncData(value);
  }

  Future<void> add(int delta) async => _set(
    (state.value ?? const WaterState()).add(
      todayKey(ref.read(clockProvider)),
      delta,
    ),
  );

  Future<void> setGoal(int goal) async =>
      _set((state.value ?? const WaterState()).withGoal(goal));
}

final waterProvider = AsyncNotifierProvider<WaterController, WaterState>(
  WaterController.new,
);

class RoutineController extends AsyncNotifier<RoutineState> {
  @override
  FutureOr<RoutineState> build() async => RoutineState.fromJsonString(
    await ref.read(localStoreProvider).read(_key(ref, 'routine')),
  );

  Future<void> _set(RoutineState value) async {
    await ref
        .read(localStoreProvider)
        .write(_key(ref, 'routine'), value.toJsonString());
    state = AsyncData(value);
  }

  RoutineState get _current => state.value ?? const RoutineState();

  Future<void> add(String title) async => _set(_current.add(title));

  Future<void> remove(int id) async => _set(_current.remove(id));

  Future<void> toggle(int id) async =>
      _set(_current.toggle(todayKey(ref.read(clockProvider)), id));
}

final routineProvider = AsyncNotifierProvider<RoutineController, RoutineState>(
  RoutineController.new,
);

class BabyNamesController extends AsyncNotifier<BabyNamesState> {
  @override
  FutureOr<BabyNamesState> build() async => BabyNamesState.fromJsonString(
    await ref.read(localStoreProvider).read(_key(ref, 'baby_names')),
  );

  Future<void> _set(BabyNamesState value) async {
    await ref
        .read(localStoreProvider)
        .write(_key(ref, 'baby_names'), value.toJsonString());
    state = AsyncData(value);
  }

  BabyNamesState get _current => state.value ?? const BabyNamesState();

  Future<void> add(String name) async => _set(_current.add(name));

  Future<void> toggleFavorite(String name) async =>
      _set(_current.toggleFavorite(name));

  Future<void> remove(String name) async => _set(_current.remove(name));
}

final babyNamesProvider =
    AsyncNotifierProvider<BabyNamesController, BabyNamesState>(
      BabyNamesController.new,
    );

class ContractionHistoryController
    extends AsyncNotifier<ContractionTimerState> {
  @override
  FutureOr<ContractionTimerState> build() async =>
      ContractionTimerState.fromJsonString(
        await ref.read(localStoreProvider).read(_key(ref, 'contractions')),
      );

  Future<void> save(ContractionTimerState value) async {
    final store = ref.read(localStoreProvider);
    final key = _key(ref, 'contractions');
    if (value.records.isEmpty) {
      await store.remove(key);
    } else {
      await store.write(key, value.toJsonString());
    }
  }
}

final contractionHistoryProvider =
    AsyncNotifierProvider<ContractionHistoryController, ContractionTimerState>(
      ContractionHistoryController.new,
    );

class KickCounterController extends AsyncNotifier<KickCounterState> {
  @override
  FutureOr<KickCounterState> build() async => KickCounterState.fromJsonString(
    await ref.read(localStoreProvider).read(_key(ref, 'kicks')),
    now: ref.read(clockProvider).now(),
  );

  Future<void> save(KickCounterState value) async {
    final store = ref.read(localStoreProvider);
    final key = _key(ref, 'kicks');
    if (value.count == 0) {
      await store.remove(key);
    } else {
      await store.write(key, value.toJsonString());
    }
  }
}

final kickCounterProvider =
    AsyncNotifierProvider<KickCounterController, KickCounterState>(
      KickCounterController.new,
    );
