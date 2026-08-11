import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdv_saas/core/utils/quantity.dart';
import 'package:pdv_saas/features/auth/application/auth_providers.dart';
import 'package:pdv_saas/features/auth/domain/entities/app_session.dart';
import 'package:pdv_saas/features/inventory/application/ingredient_list_notifier.dart';
import 'package:pdv_saas/features/inventory/application/inventory_providers.dart';
import 'package:pdv_saas/features/inventory/domain/entities/ingredient.dart';
import 'package:pdv_saas/features/inventory/domain/entities/stock_unit.dart';
import 'package:pdv_saas/features/organization/application/organization_providers.dart';
import 'package:pdv_saas/features/organization/domain/entities/organization_membership.dart';

import '../../auth/fakes/fake_auth_repository.dart';
import '../../organization/fakes/fake_organization_repository.dart';
import '../fakes/fake_ingredient_repository.dart';

void main() {
  group('IngredientListNotifier', () {
    test(
      'sem sessão, retorna lista vazia sem consultar o repositório',
      () async {
        final fakeAuth = FakeAuthRepository();
        final fakeOrg = FakeOrganizationRepository();
        final fakeIngredients = FakeIngredientRepository()
          ..ingredientsToReturn = [
            Ingredient(
              id: 'i1',
              organizationId: 'org-1',
              locationId: 'loc-1',
              name: 'Arroz',
              unit: StockUnit.gram,
              currentQuantity: Quantity.fromDecimal(1000),
              active: true,
              createdAt: DateTime(2026),
            ),
          ];
        final container = ProviderContainer(
          overrides: [
            authRepositoryProvider.overrideWithValue(fakeAuth),
            organizationRepositoryProvider.overrideWithValue(fakeOrg),
            ingredientRepositoryProvider.overrideWithValue(fakeIngredients),
          ],
        );
        addTearDown(container.dispose);
        addTearDown(fakeAuth.dispose);

        final result = await container.read(
          ingredientListNotifierProvider.future,
        );
        expect(result, isEmpty);
      },
    );

    test('com organização, retorna os ingredientes da unidade', () async {
      const session = AppSession(userId: 'u1', email: 'a@b.com');
      const membership = OrganizationMembership(
        organizationId: 'org-1',
        locationId: 'loc-1',
        role: OrgRole.owner,
      );
      final ingredient = Ingredient(
        id: 'i1',
        organizationId: 'org-1',
        locationId: 'loc-1',
        name: 'Arroz',
        unit: StockUnit.gram,
        currentQuantity: Quantity.fromDecimal(1000),
        active: true,
        createdAt: DateTime(2026),
      );
      final fakeAuth = FakeAuthRepository(initialSession: session);
      final fakeOrg = FakeOrganizationRepository(membership: membership);
      final fakeIngredients = FakeIngredientRepository()
        ..ingredientsToReturn = [ingredient];
      final container = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(fakeAuth),
          organizationRepositoryProvider.overrideWithValue(fakeOrg),
          ingredientRepositoryProvider.overrideWithValue(fakeIngredients),
        ],
      );
      addTearDown(container.dispose);
      addTearDown(fakeAuth.dispose);

      final result = await container.read(
        ingredientListNotifierProvider.future,
      );
      expect(result, [ingredient]);
    });
  });
}
