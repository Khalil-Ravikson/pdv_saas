import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdv_saas/core/errors/app_exception.dart';
import 'package:pdv_saas/core/utils/money.dart';
import 'package:pdv_saas/features/auth/application/auth_providers.dart';
import 'package:pdv_saas/features/auth/domain/entities/app_session.dart';
import 'package:pdv_saas/features/organization/application/organization_membership_notifier.dart';
import 'package:pdv_saas/features/organization/application/organization_providers.dart';
import 'package:pdv_saas/features/organization/domain/entities/organization_membership.dart';
import 'package:pdv_saas/features/products/application/edit_product_form_notifier.dart';
import 'package:pdv_saas/features/products/application/products_providers.dart';

import '../../auth/fakes/fake_auth_repository.dart';
import '../../organization/fakes/fake_organization_repository.dart';
import '../fakes/fake_product_repository.dart';

void main() {
  const session = AppSession(userId: 'u1', email: 'a@b.com');

  Future<ProviderContainer> buildContainer({
    required OrgRole role,
    required FakeProductRepository fakeProducts,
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
        productRepositoryProvider.overrideWithValue(fakeProducts),
      ],
    );
    addTearDown(fakeAuth.dispose);
    await container.read(organizationMembershipNotifierProvider.future);
    return container;
  }

  group('EditProductFormNotifier', () {
    test('owner: submit atualiza o produto com sucesso', () async {
      final fake = FakeProductRepository();
      final container = await buildContainer(
        role: OrgRole.owner,
        fakeProducts: fake,
      );
      addTearDown(container.dispose);
      container.listen(editProductFormNotifierProvider, (_, _) {});

      await container
          .read(editProductFormNotifierProvider.notifier)
          .submit(
            id: 'prod-1',
            name: 'Coca-Cola',
            price: Money.fromCents(500),
            stockControlled: false,
          );

      final state = container.read(editProductFormNotifierProvider);
      expect(state.hasError, isFalse);
      expect(fake.updateCalled, isTrue);
    });

    test('employee: bloqueado sem chamar o repositório', () async {
      final fake = FakeProductRepository();
      final container = await buildContainer(
        role: OrgRole.employee,
        fakeProducts: fake,
      );
      addTearDown(container.dispose);
      container.listen(editProductFormNotifierProvider, (_, _) {});

      await container
          .read(editProductFormNotifierProvider.notifier)
          .submit(
            id: 'prod-1',
            name: 'Coca-Cola',
            price: Money.fromCents(500),
            stockControlled: false,
          );

      final state = container.read(editProductFormNotifierProvider);
      expect(state.error, isA<PermissionException>());
      expect(fake.updateCalled, isFalse);
    });
  });
}
