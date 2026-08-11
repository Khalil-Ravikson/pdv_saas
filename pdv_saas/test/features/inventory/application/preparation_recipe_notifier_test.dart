import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdv_saas/core/errors/app_exception.dart';
import 'package:pdv_saas/core/utils/quantity.dart';
import 'package:pdv_saas/features/auth/application/auth_providers.dart';
import 'package:pdv_saas/features/auth/domain/entities/app_session.dart';
import 'package:pdv_saas/features/inventory/application/inventory_providers.dart';
import 'package:pdv_saas/features/inventory/application/preparation_recipe_notifier.dart';
import 'package:pdv_saas/features/inventory/domain/entities/preparation_ingredient.dart';
import 'package:pdv_saas/features/inventory/domain/repositories/preparation_repository.dart';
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

  group('PreparationRecipeNotifier', () {
    test('load traz a receita existente', () async {
      final fake = FakePreparationRepository()
        ..recipeToReturn = [
          const PreparationIngredient(
            id: 'r1',
            preparationId: 'prep-1',
            ingredientId: 'ing-1',
            quantityPerUnit: Quantity.fromMilliunits(400),
          ),
        ];
      final container = await buildContainer(
        role: OrgRole.owner,
        fakePreparations: fake,
      );
      addTearDown(container.dispose);

      await container
          .read(preparationRecipeNotifierProvider.notifier)
          .load('prep-1');

      final state = container.read(preparationRecipeNotifierProvider);
      expect(state.value, hasLength(1));
    });

    test('owner: save recria a receita com sucesso', () async {
      final fake = FakePreparationRepository();
      final container = await buildContainer(
        role: OrgRole.owner,
        fakePreparations: fake,
      );
      addTearDown(container.dispose);

      final ok = await container
          .read(preparationRecipeNotifierProvider.notifier)
          .save(
            preparationId: 'prep-1',
            organizationId: 'org-1',
            items: [
              PreparationIngredientInput(
                ingredientId: 'ing-1',
                quantityPerUnit: Quantity.fromDecimal(0.4),
              ),
            ],
          );

      expect(ok, isTrue);
      expect(fake.setRecipeCalled, isTrue);
    });

    test('employee: bloqueado sem chamar o repositório', () async {
      final fake = FakePreparationRepository();
      final container = await buildContainer(
        role: OrgRole.employee,
        fakePreparations: fake,
      );
      addTearDown(container.dispose);

      final ok = await container
          .read(preparationRecipeNotifierProvider.notifier)
          .save(
            preparationId: 'prep-1',
            organizationId: 'org-1',
            items: [
              PreparationIngredientInput(
                ingredientId: 'ing-1',
                quantityPerUnit: Quantity.fromDecimal(0.4),
              ),
            ],
          );

      expect(ok, isFalse);
      expect(fake.setRecipeCalled, isFalse);
      final state = container.read(preparationRecipeNotifierProvider);
      expect(state.error, isA<PermissionException>());
    });
  });
}
