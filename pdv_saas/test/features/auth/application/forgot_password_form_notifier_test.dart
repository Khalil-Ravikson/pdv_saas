import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdv_saas/core/errors/app_exception.dart';
import 'package:pdv_saas/features/auth/application/auth_providers.dart';
import 'package:pdv_saas/features/auth/application/forgot_password_form_notifier.dart';

import '../fakes/fake_auth_repository.dart';

void main() {
  group('ForgotPasswordFormNotifier', () {
    test(
      'submit transiciona AsyncLoading -> AsyncData em caso de sucesso',
      () async {
        final fake = FakeAuthRepository();
        final container = ProviderContainer(
          overrides: [authRepositoryProvider.overrideWithValue(fake)],
        );
        addTearDown(container.dispose);
        addTearDown(fake.dispose);
        container.listen(forgotPasswordFormNotifierProvider, (_, _) {});

        final notifier = container.read(
          forgotPasswordFormNotifierProvider.notifier,
        );
        await notifier.submit(email: 'a@b.com');

        final state = container.read(forgotPasswordFormNotifierProvider);
        expect(state.hasValue, isTrue);
        expect(state.hasError, isFalse);
      },
    );

    test('submit propaga NetworkException em falha de rede', () async {
      final fake = FakeAuthRepository()
        ..sendPasswordResetEmailException = const NetworkException();
      final container = ProviderContainer(
        overrides: [authRepositoryProvider.overrideWithValue(fake)],
      );
      addTearDown(container.dispose);
      addTearDown(fake.dispose);
      container.listen(forgotPasswordFormNotifierProvider, (_, _) {});

      final notifier = container.read(
        forgotPasswordFormNotifierProvider.notifier,
      );
      await notifier.submit(email: 'a@b.com');

      final state = container.read(forgotPasswordFormNotifierProvider);
      expect(state.error, isA<NetworkException>());
    });
  });
}
