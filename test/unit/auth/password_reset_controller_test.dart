import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/core/errors/app_failure.dart';
import 'package:yanibasi_app/features/auth/data/auth_repository.dart';
import 'package:yanibasi_app/features/auth/presentation/password_reset_controller.dart';

import '../../fake/fake_auth_repository.dart';

void main() {
  ProviderContainer kur(FakeAuthRepository fake) {
    final container = ProviderContainer(
      overrides: [authRepositoryProvider.overrideWithValue(fake)],
    );
    addTearDown(container.dispose);
    return container;
  }

  PasswordResetState durum(ProviderContainer c) =>
      c.read(passwordResetControllerProvider);

  group('PasswordResetController', () {
    test('adımlar enterEmail → enterCode → done', () async {
      final fake = FakeAuthRepository();
      final container = kur(fake);
      final controller = container.read(
        passwordResetControllerProvider.notifier,
      );

      expect(durum(container).step, PasswordResetStep.enterEmail);

      await controller.sendCode('a@b.com');
      expect(durum(container).step, PasswordResetStep.enterCode);
      expect(durum(container).email, 'a@b.com');
      expect(
        durum(container).infoMessage,
        'E-posta adresin kayıtlıysa 6 haneli bir kod gönderdik.',
      );

      await controller.confirm(code: '123456', newPassword: 'yeniSifre123');
      expect(durum(container).step, PasswordResetStep.done);
      expect(durum(container).isSubmitting, isFalse);
      expect(fake.lastCode, '123456');
      expect(fake.lastNewPassword, 'yeniSifre123');
    });

    test('hatalı kodda enterCode\'da kalır ve mesaj gösterir', () async {
      final fake = FakeAuthRepository();
      final container = kur(fake);
      final controller = container.read(
        passwordResetControllerProvider.notifier,
      );

      await controller.sendCode('a@b.com');
      fake.errorToThrow = const AuthFailure(
        'Kod hatalı ya da süresi dolmuş. Yeni kod iste.',
      );
      await controller.confirm(code: '000000', newPassword: 'yeniSifre123');

      expect(durum(container).step, PasswordResetStep.enterCode);
      expect(
        durum(container).errorMessage,
        'Kod hatalı ya da süresi dolmuş. Yeni kod iste.',
      );
      expect(durum(container).isSubmitting, isFalse);
    });

    test('updatePassword yalnızca kod doğrulanınca çağrılır', () async {
      final fake = FakeAuthRepository();
      final container = kur(fake);
      final controller = container.read(
        passwordResetControllerProvider.notifier,
      );

      await controller.sendCode('a@b.com');
      fake.errorToThrow = const AuthFailure();
      await controller.confirm(code: '000000', newPassword: 'yeniSifre123');

      expect(fake.verifyCodeCalls, 1);
      expect(fake.updatePasswordCalls, 0);

      fake.errorToThrow = null;
      await controller.confirm(code: '123456', newPassword: 'yeniSifre123');

      expect(fake.verifyCodeCalls, 2);
      expect(fake.updatePasswordCalls, 1);
    });

    test('kod gönderilemezse enterEmail\'de kalır', () async {
      final fake = FakeAuthRepository()..errorToThrow = const NetworkFailure();
      final container = kur(fake);

      await container
          .read(passwordResetControllerProvider.notifier)
          .sendCode('a@b.com');

      expect(durum(container).step, PasswordResetStep.enterEmail);
      expect(durum(container).errorMessage, const NetworkFailure().userMessage);
    });

    test('resendCode aynı e-postaya yeniden kod gönderir', () async {
      final fake = FakeAuthRepository();
      final container = kur(fake);
      final controller = container.read(
        passwordResetControllerProvider.notifier,
      );

      await controller.sendCode('a@b.com');
      await controller.resendCode();

      expect(fake.sendCodeCalls, 2);
      expect(fake.lastEmail, 'a@b.com');
    });

    test('beklenmeyen hatanın ham metni kullanıcıya gösterilmez', () async {
      final fake = FakeAuthRepository()
        ..errorToThrow = Exception('gizli sunucu detayı');
      final container = kur(fake);

      await container
          .read(passwordResetControllerProvider.notifier)
          .sendCode('a@b.com');

      expect(durum(container).errorMessage, const UnknownFailure().userMessage);
      expect(durum(container).errorMessage, isNot(contains('gizli')));
    });

    test('reset başlangıç durumuna döndürür', () async {
      final fake = FakeAuthRepository();
      final container = kur(fake);
      final controller = container.read(
        passwordResetControllerProvider.notifier,
      );

      await controller.sendCode('a@b.com');
      controller.reset();

      expect(durum(container).step, PasswordResetStep.enterEmail);
      expect(durum(container).email, '');
    });
  });
}
