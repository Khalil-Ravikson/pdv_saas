import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdv_saas/core/errors/app_exception.dart';
import 'package:pdv_saas/features/auth/application/auth_providers.dart';
import 'package:pdv_saas/features/auth/application/login_form_notifier.dart';

import '../fakes/fake_auth_repository.dart';

void main() {
  group('LoginFormNotifier', () {
    test(
      'submit transiciona AsyncLoading -> AsyncData em caso de sucesso',
      () async {
        final fake = FakeAuthRepository();
        final container = ProviderContainer(
          overrides: [authRepositoryProvider.overrideWithValue(fake)],
        );
        addTearDown(container.dispose);
        addTearDown(fake.dispose);
        container.listen(loginFormNotifierProvider, (_, _) {});

        final notifier = container.read(loginFormNotifierProvider.notifier);
        await notifier.submit(email: 'a@b.com', password: '123456');

        final state = container.read(loginFormNotifierProvider);
        expect(state.hasValue, isTrue);
        expect(state.hasError, isFalse);
      },
    );

    test(
      'submit propaga ValidationException em credenciais inválidas',
      () async {
        final fake = FakeAuthRepository()
          ..signInException = const ValidationException(
            'E-mail ou senha inválidos.',
          );
        final container = ProviderContainer(
          overrides: [authRepositoryProvider.overrideWithValue(fake)],
        );
        addTearDown(container.dispose);
        addTearDown(fake.dispose);
        container.listen(loginFormNotifierProvider, (_, _) {});

        final notifier = container.read(loginFormNotifierProvider.notifier);
        await notifier.submit(email: 'a@b.com', password: 'wrong');

        final state = container.read(loginFormNotifierProvider);
        expect(state.error, isA<ValidationException>());
      },
    );

    test('submit propaga NetworkException em falha de rede', () async {
      final fake = FakeAuthRepository()
        ..signInException = const NetworkException();
      final container = ProviderContainer(
        overrides: [authRepositoryProvider.overrideWithValue(fake)],
      );
      addTearDown(container.dispose);
      addTearDown(fake.dispose);
      container.listen(loginFormNotifierProvider, (_, _) {});

      final notifier = container.read(loginFormNotifierProvider.notifier);
      await notifier.submit(email: 'a@b.com', password: '123456');

      final state = container.read(loginFormNotifierProvider);
      expect(state.error, isA<NetworkException>());
    });
  });
}
