import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdv_saas/core/errors/app_exception.dart';
import 'package:pdv_saas/features/organization/application/create_organization_form_notifier.dart';
import 'package:pdv_saas/features/organization/application/organization_providers.dart';

import '../fakes/fake_organization_repository.dart';

void main() {
  group('CreateOrganizationFormNotifier', () {
    test(
      'submit transiciona AsyncLoading -> AsyncData em caso de sucesso',
      () async {
        final fake = FakeOrganizationRepository();
        final container = ProviderContainer(
          overrides: [organizationRepositoryProvider.overrideWithValue(fake)],
        );
        addTearDown(container.dispose);
        container.listen(createOrganizationFormNotifierProvider, (_, _) {});

        final notifier = container.read(
          createOrganizationFormNotifierProvider.notifier,
        );
        await notifier.submit(name: 'Minha Lanchonete');

        final state = container.read(createOrganizationFormNotifierProvider);
        expect(state.hasValue, isTrue);
        expect(state.hasError, isFalse);
      },
    );

    test(
      'submit propaga ValidationException se já houver organização',
      () async {
        final fake = FakeOrganizationRepository()
          ..createException = const ValidationException(
            'Você já pertence a uma organização.',
          );
        final container = ProviderContainer(
          overrides: [organizationRepositoryProvider.overrideWithValue(fake)],
        );
        addTearDown(container.dispose);
        container.listen(createOrganizationFormNotifierProvider, (_, _) {});

        final notifier = container.read(
          createOrganizationFormNotifierProvider.notifier,
        );
        await notifier.submit(name: 'Minha Lanchonete');

        final state = container.read(createOrganizationFormNotifierProvider);
        expect(state.error, isA<ValidationException>());
      },
    );
  });
}
