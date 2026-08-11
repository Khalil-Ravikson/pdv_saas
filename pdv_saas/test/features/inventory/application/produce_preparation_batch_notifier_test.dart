import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdv_saas/core/errors/app_exception.dart';
import 'package:pdv_saas/core/utils/quantity.dart';
import 'package:pdv_saas/features/auth/application/auth_providers.dart';
import 'package:pdv_saas/features/auth/domain/entities/app_session.dart';
import 'package:pdv_saas/features/inventory/application/inventory_providers.dart';
import 'package:pdv_saas/features/inventory/application/produce_preparation_batch_notifier.dart';
import 'package:pdv_saas/features/organization/application/organization_membership_notifier.dart';
import 'package:pdv_saas/features/organization/application/organization_providers.dart';
import 'package:pdv_saas/features/organization/domain/entities/organization_membership.dart';

import '../../auth/fakes/fake_auth_repository.dart';
import '../../organization/fakes/fake_organization_repository.dart';
import '../fakes/fake_preparation_repository.dart';

void main() {
  const session = AppSession(userId: 'u1', email: 'a@b.com');

  Future<ProviderContainer> buildContainer({
    required OrgRole role,
    required FakePreparationRepository fakePreparations,
  }) async {
    final membership = OrganizationMembership(
      organizationId: 'org-1',
      locationId: 'loc-1',
      role: role,
    );
    final fakeAuth = FakeAuthRepository(initialSession: session);
    final fakeOrg = FakeOrganizationRepository(membership: membership);
    final container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(fakeAuth),
        organizationRepositoryProvider.overrideWithValue(fakeOrg),
        preparationRepositoryProvider.overrideWithValue(fakePreparations),
      ],
    );
    addTearDown(fakeAuth.dispose);
    await container.read(organizationMembershipNotifierProvider.future);
    return container;
  }

  group('ProducePreparationBatchNotifier', () {
    test('owner: registra o lote com sucesso', () async {
      final fake = FakePreparationRepository();
      final container = await buildContainer(
        role: OrgRole.owner,
        fakePreparations: fake,
      );
      addTearDown(container.dispose);
      container.listen(producePreparationBatchNotifierProvider, (_, _) {});

      await container
          .read(producePreparationBatchNotifierProvider.notifier)
          .submit(
            preparationId: 'prep-1',
            quantityProduced: Quantity.fromDecimal(2500),
          );

      final state = container.read(producePreparationBatchNotifierProvider);
      expect(state.hasError, isFalse);
      expect(state.value, isNotNull);
      expect(fake.produceBatchCalled, isTrue);
    });

    test('employee: também pode registrar um lote', () async {
      final fake = FakePreparationRepository();
      final container = await buildContainer(
        role: OrgRole.employee,
        fakePreparations: fake,
      );
      addTearDown(container.dispose);
      container.listen(producePreparationBatchNotifierProvider, (_, _) {});

      await container
          .read(producePreparationBatchNotifierProvider.notifier)
          .submit(
            preparationId: 'prep-1',
            quantityProduced: Quantity.fromDecimal(2500),
          );

      final state = container.read(producePreparationBatchNotifierProvider);
      expect(state.hasError, isFalse);
      expect(fake.produceBatchCalled, isTrue);
    });
  });

  test(
    'permissão negada não chama o repositório (guard funciona sem membership)',
    () async {
      final fake = FakePreparationRepository();
      final fakeAuth = FakeAuthRepository();
      final fakeOrg = FakeOrganizationRepository();
      final container = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(fakeAuth),
          organizationRepositoryProvider.overrideWithValue(fakeOrg),
          preparationRepositoryProvider.overrideWithValue(fake),
        ],
      );
      addTearDown(container.dispose);
      addTearDown(fakeAuth.dispose);
      container.listen(producePreparationBatchNotifierProvider, (_, _) {});

      await container
          .read(producePreparationBatchNotifierProvider.notifier)
          .submit(
            preparationId: 'prep-1',
            quantityProduced: Quantity.fromDecimal(2500),
          );

      final state = container.read(producePreparationBatchNotifierProvider);
      expect(state.error, isA<PermissionException>());
      expect(fake.produceBatchCalled, isFalse);
    },
  );
}
