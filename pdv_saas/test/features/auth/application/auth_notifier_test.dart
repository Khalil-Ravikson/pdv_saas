import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdv_saas/features/auth/application/auth_notifier.dart';
import 'package:pdv_saas/features/auth/application/auth_providers.dart';
import 'package:pdv_saas/features/auth/domain/entities/app_session.dart';

import '../fakes/fake_auth_repository.dart';

void main() {
  group('AuthNotifier', () {
    test('estado inicial reflete currentSession nulo', () {
      final fake = FakeAuthRepository();
      final container = ProviderContainer(
        overrides: [authRepositoryProvider.overrideWithValue(fake)],
      );
      addTearDown(container.dispose);
      addTearDown(fake.dispose);

      expect(container.read(authNotifierProvider).value, isNull);
    });

    test('estado inicial reflete currentSession existente', () {
      const session = AppSession(userId: 'u1', email: 'a@b.com');
      final fake = FakeAuthRepository(initialSession: session);
      final container = ProviderContainer(
        overrides: [authRepositoryProvider.overrideWithValue(fake)],
      );
      addTearDown(container.dispose);
      addTearDown(fake.dispose);

      expect(container.read(authNotifierProvider).value, session);
    });

    test('atualiza o estado quando o stream de auth emite', () async {
      final fake = FakeAuthRepository();
      final container = ProviderContainer(
        overrides: [authRepositoryProvider.overrideWithValue(fake)],
      );
      addTearDown(container.dispose);
      addTearDown(fake.dispose);

      container.read(authNotifierProvider); // inicializa e assina o stream

      const session = AppSession(userId: 'u2', email: 'c@d.com');
      fake.emit(session);
      await Future<void>.delayed(Duration.zero);

      expect(container.read(authNotifierProvider).value, session);
    });
  });
}
