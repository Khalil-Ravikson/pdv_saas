import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdv_saas/core/utils/money.dart';
import 'package:pdv_saas/features/auth/application/auth_providers.dart';
import 'package:pdv_saas/features/auth/domain/entities/app_session.dart';
import 'package:pdv_saas/features/organization/application/organization_providers.dart';
import 'package:pdv_saas/features/organization/domain/entities/organization_membership.dart';
import 'package:pdv_saas/features/products/application/product_list_notifier.dart';
import 'package:pdv_saas/features/products/application/products_providers.dart';
import 'package:pdv_saas/features/products/domain/entities/product.dart';

import '../../auth/fakes/fake_auth_repository.dart';
import '../../organization/fakes/fake_organization_repository.dart';
import '../fakes/fake_product_repository.dart';

void main() {
  group('ProductListNotifier', () {
    test(
      'sem sessão, retorna lista vazia sem consultar o repositório de produtos',
      () async {
        final fakeAuth = FakeAuthRepository();
        final fakeOrg = FakeOrganizationRepository();
        final fakeProducts = FakeProductRepository()
          ..productsToReturn = [
            Product(
              id: 'p1',
              organizationId: 'org-1',
              locationId: 'loc-1',
              name: 'Coca-Cola',
              price: Money.fromCents(500),
              stockControlled: false,
              active: true,
              createdAt: DateTime(2026),
            ),
          ];
        final container = ProviderContainer(
          overrides: [
            authRepositoryProvider.overrideWithValue(fakeAuth),
            organizationRepositoryProvider.overrideWithValue(fakeOrg),
            productRepositoryProvider.overrideWithValue(fakeProducts),
          ],
        );
        addTearDown(container.dispose);
        addTearDown(fakeAuth.dispose);

        final result = await container.read(productListNotifierProvider.future);
        expect(result, isEmpty);
      },
    );

    test('com organização, retorna os produtos da unidade', () async {
      const session = AppSession(userId: 'u1', email: 'a@b.com');
      const membership = OrganizationMembership(
        organizationId: 'org-1',
        locationId: 'loc-1',
        role: OrgRole.owner,
      );
      final product = Product(
        id: 'p1',
        organizationId: 'org-1',
        locationId: 'loc-1',
        name: 'Coca-Cola',
        price: Money.fromCents(500),
        stockControlled: false,
        active: true,
        createdAt: DateTime(2026),
      );
      final fakeAuth = FakeAuthRepository(initialSession: session);
      final fakeOrg = FakeOrganizationRepository(membership: membership);
      final fakeProducts = FakeProductRepository()
        ..productsToReturn = [product];
      final container = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(fakeAuth),
          organizationRepositoryProvider.overrideWithValue(fakeOrg),
          productRepositoryProvider.overrideWithValue(fakeProducts),
        ],
      );
      addTearDown(container.dispose);
      addTearDown(fakeAuth.dispose);

      final result = await container.read(productListNotifierProvider.future);
      expect(result, [product]);
    });
  });
}
