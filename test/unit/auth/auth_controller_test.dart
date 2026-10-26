import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/core/errors/app_failure.dart';
import 'package:yanibasi_app/features/auth/data/auth_repository.dart';
import 'package:yanibasi_app/features/auth/presentation/auth_controller.dart';

import '../../fake/fake_auth_repository.dart';

void main() {
  ProviderContainer kur(FakeAuthRepository fake) {
    final container = ProviderContainer(
      overrides: [authRepositoryProvider.overrideWithValue(fake)],
    );
    addTearDown(container.dispose);
    return container;
  }

  group('AuthController', () {
    test('başarılı giriş → AsyncData', () async {
      final fake = FakeAuthRepository();
      final container = kur(fake);

      await container
          .read(authControllerProvider.notifier)
          .signIn(email: 'a@b.com', password: '12345678');

      expect(container.read(authControllerProvider), isA<AsyncData<void>>());
      expect(fake.signInCalls, 1);
      expect(fake.lastEmail, 'a@b.com');
    });

    test('hatalı giriş → AsyncError ve AuthFailure', () async {
      final fake = FakeAuthRepository()
        ..errorToThrow = const AuthFailure('E-posta veya şifre hatalı.');
      final container = kur(fake);

      await container
          .read(authControllerProvider.notifier)
          .signIn(email: 'a@b.com', password: 'yanlis');

      final state = container.read(authControllerProvider);
      expect(state.hasError, isTrue);
      expect(state.error, isA<AuthFailure>());
      expect(userMessageOf(state.error!), 'E-posta veya şifre hatalı.');
    });

    test('yüklenirken ikinci signIn çağrısı fake\'e ulaşmaz', () async {
      final fake = FakeAuthRepository()..gate = Completer<void>();
      final container = kur(fake);
      final notifier = container.read(authControllerProvider.notifier);

      final ilkCagri = notifier.signIn(email: 'a@b.com', password: '12345678');
      expect(container.read(authControllerProvider).isLoading, isTrue);

      await notifier.signIn(email: 'a@b.com', password: '12345678');
      expect(fake.signInCalls, 1);

      fake.gate!.complete();
      await ilkCagri;

      expect(container.read(authControllerProvider), isA<AsyncData<void>>());
      expect(fake.signInCalls, 1);
    });

    test('signUp değerleri repository\'ye iletir', () async {
      final fake = FakeAuthRepository();
      final container = kur(fake);

      await container
          .read(authControllerProvider.notifier)
          .signUp(email: 'a@b.com', password: '12345678', displayName: 'Ayşe');

      expect(container.read(authControllerProvider), isA<AsyncData<void>>());
      expect(fake.signUpCalls, 1);
      expect(fake.lastDisplayName, 'Ayşe');
    });

    test('signOut repository\'yi çağırır', () async {
      final fake = FakeAuthRepository();
      final container = kur(fake);

      await container.read(authControllerProvider.notifier).signOut();

      expect(container.read(authControllerProvider), isA<AsyncData<void>>());
      expect(fake.signOutCalls, 1);
    });
  });
}
